import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";

const sceneContainer = document.getElementById("scene-container");
const sceneStatus = document.getElementById("scene-status");
const listName = document.getElementById("list-name");
const listDescription = document.getElementById("list-description");
const listId = document.getElementById("list-id");
const listCount = document.getElementById("list-count");
const listColor = document.getElementById("list-color");
const taskPreview = document.getElementById("task-preview");
const resetCameraButton = document.getElementById("reset-camera");
const listDrawer = document.getElementById("list-drawer");
const drawerTitle = document.getElementById("drawer-title");
const drawerDescription = document.getElementById("drawer-description");
const drawerTasks = document.getElementById("drawer-tasks");
const closeDrawerButton = document.getElementById("close-drawer");
const createListForm = document.getElementById("create-list-form");
const inputName = document.getElementById("input-name");
const inputDescription = document.getElementById("input-description");
const inputColor = document.getElementById("input-color");
const inputTasks = document.getElementById("input-tasks");

const DEFAULT_MODEL_URL = "./assets/models/avatartest.glb";
const taskLists = [];

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x08141c);
scene.fog = new THREE.Fog(0x08141c, 15, 34);

const camera = new THREE.PerspectiveCamera(
  55,
  sceneContainer.clientWidth / sceneContainer.clientHeight,
  0.1,
  100
);
camera.position.set(0, 5.5, 12);

const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.setSize(sceneContainer.clientWidth, sceneContainer.clientHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
sceneContainer.appendChild(renderer.domElement);

const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
controls.target.set(0, 2.2, 0);
controls.minDistance = 5;
controls.maxDistance = 20;
controls.maxPolarAngle = Math.PI * 0.48;

const raycaster = new THREE.Raycaster();
const pointer = new THREE.Vector2();
const interactiveAvatars = [];
let hoveredAvatar = null;
let selectedAvatar = null;
const gltfLoader = new GLTFLoader();
let loadedModelCount = 0;

buildLighting();
buildEnvironment();
await buildAvatarArea();
sceneStatus.textContent =
  "Escena lista. Crea una lista para generar su avatar en el entorno 3D.";

resetCameraButton.addEventListener("click", () => {
  camera.position.set(0, 5.5, 12);
  controls.target.set(0, 2.2, 0);
});
closeDrawerButton.addEventListener("click", closeDrawer);
createListForm.addEventListener("submit", onCreateListSubmit);

renderer.domElement.addEventListener("pointermove", onPointerMove);
renderer.domElement.addEventListener("click", onPointerClick);
window.addEventListener("resize", onResize);

animate();

function buildLighting() {
  const ambientLight = new THREE.HemisphereLight(0xbfeaff, 0x223344, 1.35);
  scene.add(ambientLight);

  const keyLight = new THREE.DirectionalLight(0xffffff, 1.85);
  keyLight.position.set(6, 11, 5);
  keyLight.castShadow = true;
  keyLight.shadow.mapSize.set(2048, 2048);
  keyLight.shadow.camera.near = 0.5;
  keyLight.shadow.camera.far = 30;
  scene.add(keyLight);

  const fillLight = new THREE.PointLight(0x5ecbff, 30, 28, 2);
  fillLight.position.set(-6, 4, 4);
  scene.add(fillLight);
}

function buildEnvironment() {
  const floor = new THREE.Mesh(
    new THREE.CircleGeometry(16, 64),
    new THREE.MeshStandardMaterial({
      color: 0x0e2530,
      roughness: 0.9,
      metalness: 0.05,
    })
  );
  floor.rotation.x = -Math.PI / 2;
  floor.receiveShadow = true;
  scene.add(floor);

  const grid = new THREE.GridHelper(24, 24, 0x4dd0e1, 0x17404f);
  grid.position.y = 0.02;
  scene.add(grid);

  const ringMaterial = new THREE.MeshBasicMaterial({
    color: 0x17404f,
    transparent: true,
    opacity: 0.46,
  });

  for (let i = 0; i < 3; i += 1) {
    const ring = new THREE.Mesh(
      new THREE.RingGeometry(3.8 + i * 2.7, 4.05 + i * 2.7, 90),
      ringMaterial
    );
    ring.rotation.x = -Math.PI / 2;
    ring.position.y = 0.01 + i * 0.002;
    scene.add(ring);
  }

  const backArch = new THREE.Mesh(
    new THREE.TorusGeometry(8.2, 0.18, 16, 90, Math.PI),
    new THREE.MeshStandardMaterial({
      color: 0x58cfff,
      emissive: 0x1a5770,
      metalness: 0.55,
      roughness: 0.22,
    })
  );
  backArch.position.set(0, 3.2, -5.5);
  backArch.rotation.z = Math.PI;
  scene.add(backArch);

  const centerBeacon = new THREE.Mesh(
    new THREE.BoxGeometry(0.6, 3.2, 0.6),
    new THREE.MeshStandardMaterial({
      color: 0xffffff,
      emissive: 0x66d9ff,
      emissiveIntensity: 1.4,
    })
  );
  centerBeacon.position.set(0, 1.6, 0);
  centerBeacon.castShadow = true;
  scene.add(centerBeacon);
}

async function buildAvatarArea() {
  await Promise.all(
    taskLists.map(async (taskList) => {
      await addAvatarToScene(taskList);
    })
  );
}

async function addAvatarToScene(taskList) {
  const avatar = await createAvatar(taskList);
  avatar.position.set(taskList.position.x, taskList.position.y, taskList.position.z);
  avatar.userData.baseY = taskList.position.y;
  scene.add(avatar);
  interactiveAvatars.push(avatar);
  return avatar;
}

async function createAvatar(taskList) {
  const avatarGroup = new THREE.Group();
  avatarGroup.userData.taskList = taskList;

  avatarGroup.add(createAvatarPlatform(taskList));

  let visualRoot = null;
  if (taskList.modelUrl) {
    try {
      visualRoot = await loadAvatarModel(taskList);
      loadedModelCount += 1;
      sceneStatus.textContent = `Modelos GLB cargados: ${loadedModelCount}/${taskLists.length}`;
    } catch (error) {
      console.error(`No se pudo cargar el modelo ${taskList.modelUrl}`, error);
      sceneStatus.textContent =
        "Escena cargada con fallback: el modelo GLB no se pudo abrir.";
    }
  }

  avatarGroup.add(visualRoot ?? createPlaceholderVisual(taskList));

  const label = createLabelSprite(taskList.name, taskList.color);
  label.position.set(0, 3.65, 0);
  avatarGroup.add(label);

  avatarGroup.traverse((child) => {
    child.userData.avatarRoot = avatarGroup;
  });

  return avatarGroup;
}

async function onCreateListSubmit(event) {
  event.preventDefault();

  const name = inputName.value.trim();
  if (!name) {
    sceneStatus.textContent = "Ponle un nombre a la lista antes de crear el avatar.";
    return;
  }

  const description = inputDescription.value.trim();
  const color = inputColor.value || "#ff8a65";
  const tasks = inputTasks.value
    .split(/\r?\n/)
    .map((task) => task.trim())
    .filter(Boolean);

  const taskList = {
    id: taskLists.length + 1,
    name,
    description:
      description || "Lista creada desde la demo de home 3D con avatar dinamico.",
    color,
    position: getNextAvatarPosition(taskLists.length),
    modelUrl: DEFAULT_MODEL_URL,
    tasks: tasks.length > 0 ? tasks : ["Tarea inicial"],
  };

  taskLists.push(taskList);
  await addAvatarToScene(taskList);
  setSelectedList(taskList);

  sceneStatus.textContent = `Lista ${taskList.name} creada y avatar anadido a la escena`;
  createListForm.reset();
  inputColor.value = "#ff8a65";
}

function getNextAvatarPosition(index) {
  const radius = 4.4;
  const angle = index * 1.15 - Math.PI / 2;

  return {
    x: Math.cos(angle) * radius,
    y: 0,
    z: Math.sin(angle) * radius,
  };
}

function createAvatarPlatform(taskList) {
  const platformGroup = new THREE.Group();

  const platform = new THREE.Mesh(
    new THREE.CylinderGeometry(1.2, 1.45, 0.36, 32),
    new THREE.MeshStandardMaterial({
      color: 0x102733,
      roughness: 0.55,
      metalness: 0.2,
    })
  );
  platform.receiveShadow = true;
  platformGroup.add(platform);

  const glowRing = new THREE.Mesh(
    new THREE.TorusGeometry(1.1, 0.08, 12, 64),
    new THREE.MeshStandardMaterial({
      color: new THREE.Color(taskList.color),
      emissive: new THREE.Color(taskList.color),
      emissiveIntensity: 1.4,
      metalness: 0.25,
      roughness: 0.35,
    })
  );
  glowRing.rotation.x = Math.PI / 2;
  glowRing.position.y = 0.23;
  platformGroup.add(glowRing);

  return platformGroup;
}

async function loadAvatarModel(taskList) {
  const gltf = await gltfLoader.loadAsync(taskList.modelUrl);
  const model = gltf.scene;
  const pivot = new THREE.Group();
  pivot.add(model);

  const initialBounds = new THREE.Box3().setFromObject(pivot);
  const initialSize = new THREE.Vector3();
  initialBounds.getSize(initialSize);
  const maxSide = Math.max(initialSize.x, initialSize.y, initialSize.z) || 1;
  const scale = 4.2 / maxSide;

  pivot.scale.setScalar(scale);

  const scaledBounds = new THREE.Box3().setFromObject(pivot);
  const center = new THREE.Vector3();
  scaledBounds.getCenter(center);
  pivot.position.set(-center.x, 0, -center.z); 

  const groundedBounds = new THREE.Box3().setFromObject(pivot);
  pivot.position.y = -groundedBounds.min.y + 0.2;

  const finalBounds = new THREE.Box3().setFromObject(pivot);
  const finalSize = new THREE.Vector3();
  finalBounds.getSize(finalSize);

  model.traverse((child) => {
    if (!child.isMesh) {
      return;
    }

    child.castShadow = true;
    child.receiveShadow = true;
    child.frustumCulled = false;

    const materials = Array.isArray(child.material)
      ? child.material
      : [child.material];

    materials.forEach((material) => {
      if (!material) {
        return;
      }

      material.side = THREE.DoubleSide;
      if ("needsUpdate" in material) {
        material.needsUpdate = true;
      }
    });
  });

  const debugRing = new THREE.Mesh(
    new THREE.TorusGeometry(1.25, 0.03, 10, 48),
    new THREE.MeshBasicMaterial({
      color: 0xffffff,
      transparent: true,
      opacity: 0.22,
    })
  );
  debugRing.rotation.x = Math.PI / 2;
  debugRing.position.y = 0.06;
  pivot.add(debugRing);

  console.info("Modelo cargado", {
    url: taskList.modelUrl,
    size: {
      x: Number(finalSize.x.toFixed(3)),
      y: Number(finalSize.y.toFixed(3)),
      z: Number(finalSize.z.toFixed(3)),
    },
  });

  return pivot;
}

function createPlaceholderVisual(taskList) {
  const visualGroup = new THREE.Group();
  visualGroup.position.y = 0.15;

  const bodyMaterial = new THREE.MeshStandardMaterial({
    color: new THREE.Color(taskList.color),
    roughness: 0.35,
    metalness: 0.15,
  });

  const body = new THREE.Mesh(
    new THREE.CapsuleGeometry(0.75, 2.2, 8, 14),
    bodyMaterial
  );
  body.position.y = 2.2;
  body.castShadow = true;
  visualGroup.add(body);

  const head = new THREE.Mesh(
    new THREE.SphereGeometry(0.62, 32, 24),
    new THREE.MeshStandardMaterial({
      color: 0xf3d7b5,
      roughness: 0.95,
    })
  );
  head.position.set(0, 4.05, 0);
  head.castShadow = true;
  visualGroup.add(head);

  const halo = new THREE.Mesh(
    new THREE.TorusGeometry(1.0, 0.08, 10, 40),
    new THREE.MeshBasicMaterial({
      color: 0xffffff,
      transparent: true,
      opacity: 0.55,
    })
  );
  halo.position.set(0, 5.0, 0);
  halo.rotation.x = Math.PI / 2;
  visualGroup.add(halo);

  const beacon = new THREE.Mesh(
    new THREE.BoxGeometry(0.22, 4.8, 0.22),
    new THREE.MeshBasicMaterial({
      color: 0xffffff,
      transparent: true,
      opacity: 0.5,
    })
  );
  beacon.position.set(0, 2.4, 0);
  visualGroup.add(beacon);

  return visualGroup;
}

function createLabelSprite(text, color) {
  const canvas = document.createElement("canvas");
  canvas.width = 512;
  canvas.height = 180;
  const context = canvas.getContext("2d");

  context.fillStyle = "rgba(8, 20, 28, 0.84)";
  context.strokeStyle = color;
  context.lineWidth = 8;
  roundRect(context, 8, 8, 496, 164, 32);
  context.fill();
  context.stroke();

  context.fillStyle = "#eef6fb";
  context.font = "700 52px Segoe UI";
  context.textAlign = "center";
  context.textBaseline = "middle";
  context.fillText(text, 256, 92);

  const texture = new THREE.CanvasTexture(canvas);
  texture.needsUpdate = true;

  const sprite = new THREE.Sprite(
    new THREE.SpriteMaterial({
      map: texture,
      transparent: true,
    })
  );
  sprite.scale.set(2.8, 0.98, 1);
  return sprite;
}

function roundRect(context, x, y, width, height, radius) {
  context.beginPath();
  context.moveTo(x + radius, y);
  context.lineTo(x + width - radius, y);
  context.quadraticCurveTo(x + width, y, x + width, y + radius);
  context.lineTo(x + width, y + height - radius);
  context.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
  context.lineTo(x + radius, y + height);
  context.quadraticCurveTo(x, y + height, x, y + height - radius);
  context.lineTo(x, y + radius);
  context.quadraticCurveTo(x, y, x + radius, y);
  context.closePath();
}

function onPointerMove(event) {
  updatePointer(event);
  raycaster.setFromCamera(pointer, camera);
  const hits = raycaster.intersectObjects(interactiveAvatars, true);
  const avatar = hits.length > 0 ? hits[0].object.userData.avatarRoot : null;

  if (hoveredAvatar !== avatar) {
    renderer.domElement.style.cursor = avatar ? "pointer" : "grab";
    hoveredAvatar = avatar;
  }
}

function onPointerClick(event) {
  updatePointer(event);
  raycaster.setFromCamera(pointer, camera);
  const hits = raycaster.intersectObjects(interactiveAvatars, true);
  if (hits.length === 0) {
    sceneStatus.textContent = "No se selecciono ningun avatar";
    return;
  }

  const avatar = hits[0].object.userData.avatarRoot;
  if (!avatar?.userData?.taskList) {
    sceneStatus.textContent = "Se hizo clic en un objeto sin lista asociada";
    return;
  }

  setSelectedList(avatar.userData.taskList);
}

function updatePointer(event) {
  const rect = renderer.domElement.getBoundingClientRect();
  pointer.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
  pointer.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;
}

function setSelectedList(taskList) {
  listName.textContent = taskList.name;
  listDescription.textContent = taskList.description;
  listId.textContent = String(taskList.id);
  listCount.textContent = String(taskList.tasks.length);
  listColor.textContent = taskList.color;
  renderTaskPreview(taskList.tasks);
  openDrawer(taskList);

  if (selectedAvatar) {
    applyAvatarSelection(selectedAvatar, false);
  }

  selectedAvatar = interactiveAvatars.find(
    (avatar) => avatar.userData.taskList.id === taskList.id
  );

  if (selectedAvatar) {
    applyAvatarSelection(selectedAvatar, true);
  }

  sceneStatus.textContent = `Avatar ${taskList.name} seleccionado`;
  listName.style.color = taskList.color;

  window.dispatchEvent(
    new CustomEvent("avatar-selected", {
      detail: taskList,
    })
  );

  window.parent?.postMessage(
    {
      type: "avatar-selected",
      payload: taskList,
    },
    "*"
  );
}

function openDrawer(taskList) {
  drawerTitle.textContent = taskList.name;
  drawerTitle.style.color = taskList.color;
  drawerDescription.textContent = taskList.description;
  drawerTasks.innerHTML = "";

  taskList.tasks.forEach((task) => {
    const item = document.createElement("li");
    item.textContent = task;
    drawerTasks.appendChild(item);
  });

  listDrawer.classList.add("is-open");
  listDrawer.setAttribute("aria-hidden", "false");
}

function closeDrawer() {
  listDrawer.classList.remove("is-open");
  listDrawer.setAttribute("aria-hidden", "true");
}

function applyAvatarSelection(avatar, isSelected) {
  avatar.scale.setScalar(isSelected ? 1.1 : 1);

  avatar.traverse((child) => {
    if (!child.material) {
      return;
    }

    const materials = Array.isArray(child.material)
      ? child.material
      : [child.material];

    materials.forEach((material) => {
      if (!material || !("emissiveIntensity" in material)) {
        return;
      }

      material.emissiveIntensity = isSelected ? 1.8 : 1.0;
    });
  });
}

function renderTaskPreview(tasks) {
  taskPreview.innerHTML = "";
  tasks.forEach((task) => {
    const item = document.createElement("li");
    item.textContent = task;
    taskPreview.appendChild(item);
  });
}

function onResize() {
  const width = sceneContainer.clientWidth;
  const height = sceneContainer.clientHeight;
  camera.aspect = width / height;
  camera.updateProjectionMatrix();
  renderer.setSize(width, height);
}

function animate() {
  requestAnimationFrame(animate);

  const elapsed = performance.now() * 0.001;
  interactiveAvatars.forEach((avatar, index) => {
    avatar.rotation.y = Math.sin(elapsed * 0.8 + index) * 0.18;
    avatar.position.y =
      (avatar.userData.baseY ?? 0) + Math.sin(elapsed * 1.4 + index * 0.7) * 0.08;
  });

  controls.update();
  renderer.render(scene, camera);
}

/*
  Sustitucion futura por tus modelos reales:

  1. Copia tus .glb a ./assets/models/
  2. Importa GLTFLoader desde three/examples/jsm/loaders/GLTFLoader.js
  3. En createAvatar(), carga el modelo segun taskList.modelUrl
  4. Conserva taskList.id en userData para abrir la lista al hacer clic
*/
