import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";

const DEFAULT_MODEL_URL = "./assets/models/avatartest.glb";

const elements = {
  sceneContainer: document.getElementById("scene-container"),
  sceneStatus: document.getElementById("scene-status"),
  form: document.getElementById("task-list-form"),
  name: document.getElementById("name"),
  description: document.getElementById("description"),
  color: document.getElementById("color"),
  containerType: document.getElementById("container_type"),
  tasksJson: document.getElementById("tasks-json"),
  emptyState: document.getElementById("empty-state"),
  listDetails: document.getElementById("list-details"),
  detailName: document.getElementById("detail-name"),
  detailDescription: document.getElementById("detail-description"),
  detailId: document.getElementById("detail-id"),
  detailType: document.getElementById("detail-type"),
  detailColor: document.getElementById("detail-color"),
  detailTasks: document.getElementById("detail-tasks"),
};

const taskLists = [];
const avatarRoots = [];
let selectedAvatar = null;

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x09151d);
scene.fog = new THREE.Fog(0x09151d, 14, 34);

const camera = new THREE.PerspectiveCamera(
  52,
  elements.sceneContainer.clientWidth / elements.sceneContainer.clientHeight,
  0.1,
  100
);
camera.position.set(0, 7, 13);

const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.setSize(
  elements.sceneContainer.clientWidth,
  elements.sceneContainer.clientHeight
);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
elements.sceneContainer.appendChild(renderer.domElement);

const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
controls.target.set(0, 1.8, 0);
controls.minDistance = 5;
controls.maxDistance = 22;
controls.maxPolarAngle = Math.PI * 0.48;

const raycaster = new THREE.Raycaster();
const pointer = new THREE.Vector2();
const gltfLoader = new GLTFLoader();

buildLights();
buildFloor();

elements.form.addEventListener("submit", onCreateTaskList);
renderer.domElement.addEventListener("click", onSceneClick);
renderer.domElement.addEventListener("pointermove", onPointerMove);
window.addEventListener("resize", onResize);

animate();

function buildLights() {
  scene.add(new THREE.HemisphereLight(0xc3efff, 0x22343d, 1.3));

  const key = new THREE.DirectionalLight(0xffffff, 1.7);
  key.position.set(8, 12, 6);
  key.castShadow = true;
  key.shadow.mapSize.set(2048, 2048);
  scene.add(key);
}

function buildFloor() {
  const floor = new THREE.Mesh(
    new THREE.CircleGeometry(18, 64),
    new THREE.MeshStandardMaterial({
      color: 0x10222c,
      roughness: 0.95,
      metalness: 0.03,
    })
  );
  floor.rotation.x = -Math.PI / 2;
  floor.receiveShadow = true;
  scene.add(floor);
}

async function onCreateTaskList(event) {
  event.preventDefault();

  const name = elements.name.value.trim();
  if (!name) {
    elements.sceneStatus.textContent = "El campo name es obligatorio.";
    return;
  }

  let rawTasks;
  try {
    rawTasks = JSON.parse(elements.tasksJson.value);
  } catch (_) {
    elements.sceneStatus.textContent = "El campo tasks JSON no es valido.";
    return;
  }

  if (!Array.isArray(rawTasks)) {
    elements.sceneStatus.textContent = "tasks debe ser un array JSON.";
    return;
  }

  const taskListId = taskLists.length + 1;
  const taskList = createTaskListItem({
    id: taskListId,
    name,
    description: elements.description.value.trim(),
    color: elements.color.value || "#ff8a65",
    container_type: elements.containerType.value || "task_list",
    tasks: rawTasks.map((task, index) =>
      createTaskItem({
        id: index + 1,
        task_list_id: taskListId,
        title: task.title ?? "",
        description: task.description ?? "",
        color: task.color ?? "blue",
        completed: task.completed ?? false,
        content: task.content ?? "",
        reminder_at: normalizeReminderAt(task.reminder_at),
        pos_x: Number(task.pos_x ?? 0),
        pos_y: Number(task.pos_y ?? 0),
        pos_z: Number(task.pos_z ?? 0),
      })
    ),
  });

  taskLists.push(taskList);
  const avatarRoot = await addAvatarForTaskList(taskList);
  selectTaskList(taskList, avatarRoot);

  elements.form.reset();
  elements.color.value = "#ff8a65";
  elements.containerType.value = "task_list";
  elements.sceneStatus.textContent = `Lista ${taskList.name} creada`;
}

function createTaskListItem({
  id,
  name,
  description,
  color,
  container_type,
  tasks,
}) {
  return {
    id,
    name,
    description,
    color,
    container_type,
    tasks,
  };
}

function createTaskItem(task) {
  return {
    id: task.id,
    title: task.title,
    description: task.description,
    color: task.color,
    completed: task.completed,
    content: task.content,
    reminder_at: task.reminder_at,
    pos_x: task.pos_x,
    pos_y: task.pos_y,
    pos_z: task.pos_z,
    task_list_id: task.task_list_id,
  };
}

async function addAvatarForTaskList(taskList) {
  const avatarRoot = new THREE.Group();
  avatarRoot.userData.taskList = taskList;

  const avatar = await loadAvatarModel(taskList.color);
  avatarRoot.add(avatar);

  const label = createLabelSprite(taskList.name, taskList.color);
  label.position.set(0, 3.4, 0);
  avatarRoot.add(label);

  const position = getAvatarPosition(avatarRoots.length);
  avatarRoot.position.set(position.x, position.y, position.z);
  avatarRoot.userData.baseY = position.y;

  avatarRoot.traverse((child) => {
    child.userData.avatarRoot = avatarRoot;
  });

  scene.add(avatarRoot);
  avatarRoots.push(avatarRoot);
  return avatarRoot;
}

async function loadAvatarModel(accentColor) {
  const gltf = await gltfLoader.loadAsync(DEFAULT_MODEL_URL);
  const root = new THREE.Group();
  const model = gltf.scene;
  root.add(model);

  const bounds = new THREE.Box3().setFromObject(root);
  const size = new THREE.Vector3();
  bounds.getSize(size);
  const maxSide = Math.max(size.x, size.y, size.z) || 1;
  root.scale.setScalar(1.9 / maxSide);

  const centeredBounds = new THREE.Box3().setFromObject(root);
  const center = new THREE.Vector3();
  centeredBounds.getCenter(center);
  root.position.set(-center.x, 0, -center.z);

  const groundedBounds = new THREE.Box3().setFromObject(root);
  root.position.y = -groundedBounds.min.y + 0.4;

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
      if ("emissive" in material) {
        material.emissive = new THREE.Color(accentColor);
        material.emissiveIntensity = 0.08;
      }
      material.needsUpdate = true;
    });
  });

  return root;
}

function getAvatarPosition(index) {
  const radius = 4.8;
  const angle = index * 0.95 - Math.PI / 2;
  return {
    x: Math.cos(angle) * radius,
    y: 0,
    z: Math.sin(angle) * radius,
  };
}

function createLabelSprite(text, color) {
  const canvas = document.createElement("canvas");
  canvas.width = 512;
  canvas.height = 180;
  const context = canvas.getContext("2d");

  context.fillStyle = "rgba(9, 21, 29, 0.92)";
  context.strokeStyle = color;
  context.lineWidth = 6;
  roundRect(context, 10, 10, 492, 160, 28);
  context.fill();
  context.stroke();

  context.fillStyle = "#edf6fb";
  context.font = "700 46px Segoe UI";
  context.textAlign = "center";
  context.textBaseline = "middle";
  context.fillText(text, 256, 90);

  const texture = new THREE.CanvasTexture(canvas);
  const sprite = new THREE.Sprite(
    new THREE.SpriteMaterial({ map: texture, transparent: true })
  );
  sprite.scale.set(2.8, 0.95, 1);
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
  const avatarRoot = pickAvatarRoot(event);
  renderer.domElement.style.cursor = avatarRoot ? "pointer" : "grab";
}

function onSceneClick(event) {
  const avatarRoot = pickAvatarRoot(event);
  if (!avatarRoot) {
    elements.sceneStatus.textContent = "No se ha seleccionado ningun avatar";
    return;
  }

  selectTaskList(avatarRoot.userData.taskList, avatarRoot);
}

function pickAvatarRoot(event) {
  const rect = renderer.domElement.getBoundingClientRect();
  pointer.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
  pointer.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;

  raycaster.setFromCamera(pointer, camera);
  const hits = raycaster.intersectObjects(avatarRoots, true);
  return hits.length > 0 ? hits[0].object.userData.avatarRoot : null;
}

function selectTaskList(taskList, avatarRoot) {
  selectedAvatar = avatarRoot;
  elements.emptyState.classList.add("hidden");
  elements.listDetails.classList.remove("hidden");

  elements.detailName.textContent = taskList.name;
  elements.detailName.style.color = taskList.color;
  elements.detailDescription.textContent = taskList.description || "Sin description";
  elements.detailId.textContent = String(taskList.id);
  elements.detailType.textContent = taskList.container_type;
  elements.detailColor.textContent = taskList.color;

  elements.detailTasks.innerHTML = "";
  taskList.tasks.forEach((task) => {
    const item = document.createElement("li");
    item.innerHTML = formatTaskMarkup(task);
    elements.detailTasks.appendChild(item);
  });

  avatarRoots.forEach((root) => {
    root.scale.setScalar(root === avatarRoot ? 1.06 : 1);
  });

  elements.sceneStatus.textContent = `Lista ${taskList.name} abierta`;
}

function formatTaskMarkup(task) {
  const status = task.completed ? "completada" : "pendiente";
  const reminder = task.reminder_at ? `<div>reminder_at: ${escapeHtml(task.reminder_at)}</div>` : "";

  return `
    <strong>${escapeHtml(task.title)}</strong>
    <span class="chip">${escapeHtml(task.color)}</span>
    <span class="chip">${status}</span>
    <div>${escapeHtml(task.description || "Sin description")}</div>
    <div>${escapeHtml(task.content || "Sin content")}</div>
    ${reminder}
    <div>pos_x: ${task.pos_x}, pos_y: ${task.pos_y}, pos_z: ${task.pos_z}</div>
    <div>task_list_id: ${task.task_list_id}</div>
  `;
}

function normalizeReminderAt(value) {
  if (!value) {
    return null;
  }
  const parsed = new Date(value);
  return Number.isNaN(parsed.getTime()) ? null : parsed.toISOString();
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll("\"", "&quot;")
    .replaceAll("'", "&#39;");
}

function onResize() {
  const width = elements.sceneContainer.clientWidth;
  const height = elements.sceneContainer.clientHeight;
  camera.aspect = width / height;
  camera.updateProjectionMatrix();
  renderer.setSize(width, height);
}

function animate() {
  requestAnimationFrame(animate);
  controls.update();
  renderer.render(scene, camera);
}
