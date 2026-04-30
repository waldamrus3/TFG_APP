import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { clone as cloneSkeleton } from 'three/addons/utils/SkeletonUtils.js';

(() => {
  const scenes = new Map();
  const MODEL_URL = 'models/avatartest.glb';
  const ENVIRONMENT_MODEL_URL = 'models/bosqueBlanco.glb';
  let avatarTemplatePromise = null;
  let environmentTemplatePromise = null;

  function colorFromId(id) {
    switch (Number(id)) {
      case 1:
        return 0xff944d;
      case 2:
        return 0x69a8ff;
      case 3:
        return 0xff5f6d;
      case 4:
        return 0x5bff9b;
      case 5:
        return 0xffcf5b;
      case 6:
        return 0xb17dff;
      case 7:
        return 0x52f3ff;
      case 8:
        return 0xff72d2;
      case 9:
        return 0x45f0ff;
      case 10:
        return 0xc9ff4d;
      case 11:
        return 0x7f8cff;
      case 12:
        return 0xb9855a;
      case 13:
        return 0x9aa8b5;
      case 14:
        return 0x2b3344;
      default:
        return 0x69a8ff;
    }
  }

  function colorFromName(name) {
    switch ((name || '').toLowerCase()) {
      case 'red':
        return 0xff5f6d;
      case 'green':
        return 0x5bff9b;
      case 'yellow':
        return 0xffcf5b;
      case 'purple':
        return 0xb17dff;
      case 'teal':
        return 0x52f3ff;
      case 'orange':
        return 0xff944d;
      case 'pink':
        return 0xff72d2;
      case 'blue':
      default:
        return 0x69a8ff;
    }
  }

  function colorFromHex(hex) {
    if (typeof hex !== 'string') {
      return null;
    }
    const normalized = hex.trim().replace('#', '');
    if (!/^[0-9a-f]{6}$/i.test(normalized)) {
      return null;
    }
    return Number.parseInt(normalized, 16);
  }

  function colorFromList(list) {
    return colorFromHex(list.colorHex)
      || (list.colorId ? colorFromId(list.colorId) : colorFromName(list.color));
  }

  function colorHexString(value) {
    return `#${value.toString(16).padStart(6, '0')}`;
  }

  function typeLabel(type) {
    switch (type) {
      case 'reminder':
        return 'Recordatorios';
      case 'notes':
        return 'Bloc de notas';
      case 'task_list':
      default:
        return 'Lista de tareas';
    }
  }

  function createLabelSprite(title, subtitle, accentHex) {
    const canvas = document.createElement('canvas');
    canvas.width = 640;
    canvas.height = 240;
    const ctx = canvas.getContext('2d');

    const gradient = ctx.createLinearGradient(0, 0, canvas.width, canvas.height);
    gradient.addColorStop(0, 'rgba(8,14,28,0.94)');
    gradient.addColorStop(1, 'rgba(18,28,52,0.94)');
    ctx.fillStyle = gradient;
    ctx.fillRect(0, 0, canvas.width, canvas.height);

    ctx.strokeStyle = 'rgba(255,255,255,0.14)';
    ctx.lineWidth = 4;
    ctx.strokeRect(12, 12, canvas.width - 24, canvas.height - 24);

    ctx.fillStyle = accentHex;
    ctx.fillRect(32, 34, 140, 12);

    ctx.fillStyle = '#eef4ff';
    ctx.font = '700 40px Arial';
    ctx.fillText((title || 'Contenedor').slice(0, 22), 32, 110);

    ctx.fillStyle = '#9fb3d6';
    ctx.font = '600 22px Arial';
    ctx.fillText((subtitle || '').slice(0, 38), 32, 154);

    const texture = new THREE.CanvasTexture(canvas);
    const material = new THREE.SpriteMaterial({
      map: texture,
      transparent: true,
      depthWrite: false,
    });
    const sprite = new THREE.Sprite(material);
    sprite.scale.set(2.6, 0.975, 1);
    return sprite;
  }

  function disposeMaterial(material) {
    if (!material) return;
    if (material.map) {
      material.map.dispose();
    }
    material.dispose();
  }

  function disposeObject(object) {
    object.traverse((child) => {
      if (child.geometry) {
        child.geometry.dispose();
      }
      if (Array.isArray(child.material)) {
        child.material.forEach(disposeMaterial);
      } else if (child.material) {
        disposeMaterial(child.material);
      }
    });
  }

  function createPlaceholderVisual(accent) {
    const group = new THREE.Group();

    const body = new THREE.Mesh(
      new THREE.CapsuleGeometry(0.55, 1.1, 10, 22),
      new THREE.MeshPhysicalMaterial({
        color: 0x18243f,
        emissive: accent,
        emissiveIntensity: 0.35,
        roughness: 0.18,
        metalness: 0.34,
        clearcoat: 1,
      })
    );
    body.position.y = 1.45;
    group.add(body);

    const head = new THREE.Mesh(
      new THREE.SphereGeometry(0.46, 24, 24),
      new THREE.MeshPhysicalMaterial({
        color: 0xe7f1ff,
        emissive: accent,
        emissiveIntensity: 0.12,
        roughness: 0.08,
      })
    );
    head.position.y = 2.65;
    group.add(head);

    const halo = new THREE.Mesh(
      new THREE.TorusGeometry(0.95, 0.05, 16, 90),
      new THREE.MeshBasicMaterial({
        color: accent,
        transparent: true,
        opacity: 0.78,
      })
    );
    halo.rotation.x = Math.PI / 2;
    halo.position.y = 0.14;
    group.add(halo);

    return group;
  }

  function loadAvatarTemplate() {
    if (avatarTemplatePromise) {
      return avatarTemplatePromise;
    }

    avatarTemplatePromise = new Promise((resolve) => {
      const loader = new GLTFLoader();
      loader.load(
        MODEL_URL,
        (gltf) => resolve(gltf.scene || null),
        undefined,
        (error) => {
          console.error('No se pudo cargar avatartest.glb', error);
          resolve(null);
        }
      );
    });

    return avatarTemplatePromise;
  }

  function loadEnvironmentTemplate() {
    if (environmentTemplatePromise) {
      return environmentTemplatePromise;
    }

    environmentTemplatePromise = new Promise((resolve) => {
      const loader = new GLTFLoader();
      loader.load(
        ENVIRONMENT_MODEL_URL,
        (gltf) => resolve(gltf.scene || null),
        undefined,
        (error) => {
          console.error('No se pudo cargar el entorno 3D', error);
          resolve(null);
        }
      );
    });

    return environmentTemplatePromise;
  }

  function cloneAvatarTemplate(template) {
    if (!template) {
      return null;
    }

    return cloneSkeleton ? cloneSkeleton(template) : template.clone(true);
  }

  function normalizeAvatarModel(model, accent, containerType) {
    const wrapper = new THREE.Group();
    wrapper.add(model);

    const initialBounds = new THREE.Box3().setFromObject(wrapper);
    const initialSize = new THREE.Vector3();
    const initialCenter = new THREE.Vector3();
    initialBounds.getSize(initialSize);
    initialBounds.getCenter(initialCenter);

    const maxSide = Math.max(initialSize.x, initialSize.y, initialSize.z) || 1;
    const scale = 0.05 / maxSide;
    wrapper.scale.setScalar(scale);

    const scaledBounds = new THREE.Box3().setFromObject(wrapper);
    const scaledCenter = new THREE.Vector3();
    scaledBounds.getCenter(scaledCenter);
    wrapper.position.set(-scaledCenter.x, 0, -scaledCenter.z);

    const groundedBounds = new THREE.Box3().setFromObject(wrapper);
    wrapper.position.y = -groundedBounds.min.y + 0.2;

    model.rotation.y = containerType === 'notes' ? 0.35 : 0;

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

        material.roughness = 'roughness' in material ? Math.min(material.roughness, 0.55) : material.roughness;
        material.metalness = 'metalness' in material ? Math.max(material.metalness, 0.2) : material.metalness;

        if ('emissive' in material) {
          material.emissive = new THREE.Color(accent);
          material.emissiveIntensity = 0.18;
        }
      });
    });

    return wrapper;
  }

  function createAvatarVisual(list, template) {
    const accent = colorFromList(list);
    const modelClone = cloneAvatarTemplate(template);
    if (!modelClone) {
      return createPlaceholderVisual(accent);
    }
    return normalizeAvatarModel(modelClone, accent, list.containerType);
  }

  function normalizeEnvironmentModel(model) {
    const wrapper = new THREE.Group();
    wrapper.add(model);

    const initialBounds = new THREE.Box3().setFromObject(wrapper);
    const initialSize = new THREE.Vector3();
    const initialCenter = new THREE.Vector3();
    initialBounds.getSize(initialSize);
    initialBounds.getCenter(initialCenter);

    const footprint = Math.max(initialSize.x, initialSize.z) || 1;
    const scale = 16 / footprint;
    wrapper.scale.setScalar(scale);

    const scaledBounds = new THREE.Box3().setFromObject(wrapper);
    const scaledCenter = new THREE.Vector3();
    scaledBounds.getCenter(scaledCenter);
    wrapper.position.set(-scaledCenter.x, 0, -scaledCenter.z);

    const groundedBounds = new THREE.Box3().setFromObject(wrapper);
    wrapper.position.y = -groundedBounds.min.y - 0.18;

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
        if ('side' in material) {
          material.side = THREE.FrontSide;
        }
      });
    });

    return wrapper;
  }

  function getAvatarPosition(index, total) {
    const radius = 5.6 + (index % 2) * 0.8;
    const angle = (index / Math.max(total, 1)) * Math.PI * 2 - Math.PI / 2;
    return {
      x: Math.cos(angle) * radius,
      y: Math.sin(index * 1.4) * 0.2,
      z: Math.sin(angle) * radius * 0.62,
      angle,
      radius,
    };
  }

  function buildAvatarNode(list, index, total, template) {
    const accent = colorFromList(list);
    const accentHex = colorHexString(accent);
    const position = getAvatarPosition(index, total);

    const root = new THREE.Group();
    root.userData.listId = list.id;
    root.userData.baseAngle = position.angle;
    root.userData.radius = position.radius;
    root.userData.baseY = position.y;
    root.userData.baseX = position.x;
    root.userData.baseZ = position.z;
    root.userData.floatOffset = Math.random() * Math.PI * 2;
    root.userData.taskList = list;

    const pedestal = new THREE.Mesh(
      new THREE.CylinderGeometry(0.9, 1.08, 0.26, 48),
      new THREE.MeshStandardMaterial({
        color: 0x10192c,
        emissive: accent,
        emissiveIntensity: 0.14,
        metalness: 0.42,
        roughness: 0.22,
      })
    );
    pedestal.receiveShadow = true;
    pedestal.position.y = 0.08;
    root.add(pedestal);
    root.userData.pedestal = pedestal;

    const halo = new THREE.Mesh(
      new THREE.TorusGeometry(1.1, 0.05, 20, 120),
      new THREE.MeshBasicMaterial({
        color: accent,
        transparent: true,
        opacity: 0.78,
      })
    );
    halo.rotation.x = Math.PI / 2;
    halo.position.y = 0.2;
    root.add(halo);
    root.userData.halo = halo;

    const avatarVisual = createAvatarVisual(list, template);
    avatarVisual.position.y = 0.2;
    root.add(avatarVisual);
    root.userData.avatarVisual = avatarVisual;

    const infoOrbit = new THREE.Group();
    const infoCount = Math.min((list.tasks || []).length, 8);
    for (let i = 0; i < infoCount; i += 1) {
      const dotAngle = (i / Math.max(infoCount, 1)) * Math.PI * 2;
      const dot = new THREE.Mesh(
        new THREE.SphereGeometry(0.05, 16, 16),
        new THREE.MeshBasicMaterial({
          color: accent,
          transparent: true,
          opacity: 0.92,
        })
      );
      dot.position.set(Math.cos(dotAngle) * 1.5, 2.1 + Math.sin(dotAngle * 2) * 0.16, Math.sin(dotAngle) * 1.5);
      infoOrbit.add(dot);
    }
    root.add(infoOrbit);
    root.userData.infoOrbit = infoOrbit;

    const label = createLabelSprite(
      list.name,
      `${typeLabel(list.containerType)} | ${list.tasks.length} items`,
      accentHex
    );
    label.position.set(0, 3.55, 0);
    root.add(label);
    root.userData.label = label;

    root.position.set(position.x, position.y, position.z);
    root.rotation.y = -position.angle + Math.PI / 2;
    root.traverse((child) => {
      child.userData.avatarRoot = root;
    });

    return root;
  }

  async function rebuildScene(state, lists) {
    const token = ++state.rebuildToken;
    const template = await loadAvatarTemplate();
    if (!scenes.has(state.hostId) || state.rebuildToken !== token) {
      return;
    }

    state.avatars.forEach((avatar) => {
      disposeObject(avatar);
      state.avatarGroup.remove(avatar);
    });
    state.avatars = [];

    lists.forEach((list, index) => {
      const avatar = buildAvatarNode(list, index, lists.length, template);
      state.avatars.push(avatar);
      state.avatarGroup.add(avatar);
    });
  }

  function ensureSize(state) {
    const width = state.host.clientWidth || 1;
    const height = state.host.clientHeight || 1;
    if (width === state.width && height === state.height) {
      return;
    }

    state.width = width;
    state.height = height;
    state.camera.aspect = width / height;
    state.camera.updateProjectionMatrix();
    state.renderer.setSize(width, height, false);
  }

  function applyAvatarSelection(avatar, isSelected) {
    if (!avatar) return;

    const targetScale = isSelected ? 1.12 : 1;
    avatar.scale.setScalar(targetScale);

    if (avatar.userData.pedestal) {
      avatar.userData.pedestal.material.emissiveIntensity = isSelected ? 0.38 : 0.14;
    }
    if (avatar.userData.halo) {
      avatar.userData.halo.material.opacity = isSelected ? 1 : 0.78;
      avatar.userData.halo.scale.setScalar(isSelected ? 1.12 : 1);
    }

    avatar.traverse((child) => {
      if (!child.material) {
        return;
      }
      const materials = Array.isArray(child.material)
        ? child.material
        : [child.material];

      materials.forEach((material) => {
        if (!material || !('emissiveIntensity' in material)) {
          return;
        }
        material.emissiveIntensity = isSelected ? 0.46 : 0.18;
      });
    });
  }

  function updateSelectionStyles(state) {
    state.avatars.forEach((avatar) => {
      applyAvatarSelection(avatar, avatar.userData.listId === state.selectedContainerId);
    });
  }

  function createStarField() {
    const geometry = new THREE.BufferGeometry();
    const vertices = [];
    for (let i = 0; i < 1600; i += 1) {
      vertices.push((Math.random() - 0.5) * 60);
      vertices.push((Math.random() - 0.5) * 36);
      vertices.push((Math.random() - 0.5) * 60);
    }
    geometry.setAttribute('position', new THREE.Float32BufferAttribute(vertices, 3));
    return new THREE.Points(
      geometry,
      new THREE.PointsMaterial({
        color: 0xa8c8ff,
        size: 0.06,
        transparent: true,
        opacity: 0.9,
      })
    );
  }

  async function createEnvironment(scene, state) {
    const root = new THREE.Group();
    scene.add(root);

    const template = await loadEnvironmentTemplate();
    if (!scenes.has(state.hostId) || !template) {
      return { root };
    }

    const environmentModel = normalizeEnvironmentModel(template.clone(true));
    root.add(environmentModel);
    return { root, environmentModel };
  }

  function pickAvatarRoot(state) {
    state.raycaster.setFromCamera(state.pointer, state.camera);
    const hits = state.raycaster.intersectObjects(state.avatarGroup.children, true);
    return hits.length > 0 ? hits[0].object.userData.avatarRoot : null;
  }

  function animate(state) {
    if (!scenes.has(state.hostId)) {
      return;
    }
    state.frame = requestAnimationFrame(() => animate(state));
    ensureSize(state);

    const time = performance.now() * 0.001;
    state.starField.rotation.y = time * 0.018;

    state.avatars.forEach((avatar) => {
      avatar.position.x = avatar.userData.baseX || 0;
      avatar.position.y = avatar.userData.baseY || 0;
      avatar.position.z = avatar.userData.baseZ || 0;
      if (avatar.userData.infoOrbit) {
        avatar.userData.infoOrbit.rotation.y = time * 0.6;
      }
      if (avatar.userData.halo) {
        avatar.userData.halo.rotation.z = time * 0.5;
      }
    });

    if (state.controls) {
      state.controls.update();
    } else {
      state.camera.position.x += ((state.pointer.x * 1.1) - state.camera.position.x) * 0.035;
      state.camera.position.y += ((1.8 + state.pointer.y * 0.9) - state.camera.position.y) * 0.035;
      state.camera.lookAt(0, 1.6, 0);
    }

    updateSelectionStyles(state);
    state.renderer.render(state.scene, state.camera);
  }

  function init(hostId) {
    if (scenes.has(hostId)) {
      return true;
    }

    const host = document.getElementById(hostId);
    if (!host) {
      console.warn('threeHomeScene: host no encontrado todavia', hostId);
      return false;
    }

    const scene = new THREE.Scene();
    scene.fog = new THREE.Fog(0x030712, 13, 34);

    const camera = new THREE.PerspectiveCamera(42, 1, 0.1, 100);
    camera.position.set(0, 1.8, 12.5);

    const renderer = new THREE.WebGLRenderer({
      antialias: true,
      alpha: true,
      powerPreference: 'high-performance',
    });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    renderer.setClearColor(0x000000, 0);
    renderer.shadowMap.enabled = true;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    host.innerHTML = '';
    host.appendChild(renderer.domElement);

    const controls = new OrbitControls(camera, renderer.domElement);
    if (controls) {
      controls.enableDamping = true;
      controls.enablePan = false;
      controls.target.set(0, 1.7, 0);
      controls.minDistance = 6;
      controls.maxDistance = 18;
      controls.maxPolarAngle = Math.PI * 0.48;
    }

    const ambient = new THREE.AmbientLight(0xffffff, 0.8);
    const hemi = new THREE.HemisphereLight(0x7eb2ff, 0x050816, 1.1);
    const key = new THREE.DirectionalLight(0xffffff, 2.1);
    key.position.set(6, 11, 8);
    key.castShadow = true;
    key.shadow.mapSize.width = 1024;
    key.shadow.mapSize.height = 1024;
    const fill = new THREE.PointLight(0xff8a5b, 2.8, 36, 2);
    fill.position.set(-6, 2, 8);
    scene.add(ambient, hemi, key, fill);

    const avatarGroup = new THREE.Group();
    scene.add(avatarGroup);

    const starField = createStarField();
    scene.add(starField);
    const state = {
      hostId,
      host,
      scene,
      camera,
      controls,
      renderer,
      avatarGroup,
      avatars: [],
      starField,
      environment: { root: null, environmentModel: null },
      pointer: new THREE.Vector2(),
      raycaster: new THREE.Raycaster(),
      width: 0,
      height: 0,
      frame: 0,
      rebuildToken: 0,
      selectedContainerId: null,
      interactionBlocked: false,
      onPointerMove(event) {
        if (state.interactionBlocked) {
          host.style.cursor = 'default';
          return;
        }
        const rect = host.getBoundingClientRect();
        state.pointer.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
        state.pointer.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;
        const hovered = pickAvatarRoot(state);
        host.style.cursor = hovered ? 'pointer' : 'default';
      },
      onPointerLeave() {
        state.pointer.set(0, 0);
        host.style.cursor = 'default';
      },
      onClick() {
        if (state.interactionBlocked) {
          return;
        }
        const avatar = pickAvatarRoot(state);
        if (!avatar) {
          state.selectedContainerId = null;
          window.dispatchEvent(
            new CustomEvent('three-home-select', {
              detail: {
                hostId: state.hostId,
                containerId: null,
              },
            })
          );
          return;
        }

        state.selectedContainerId = avatar.userData.listId;
        window.dispatchEvent(
          new CustomEvent('three-home-select', {
            detail: {
              hostId: state.hostId,
              containerId: avatar.userData.listId,
            },
          })
        );
      },
    };

    host.addEventListener('pointermove', state.onPointerMove);
    host.addEventListener('pointerleave', state.onPointerLeave);
    host.addEventListener('click', state.onClick);
    scenes.set(hostId, state);
    createEnvironment(scene, state).then((environment) => {
      if (!scenes.has(hostId)) {
        if (environment.root) {
          disposeObject(environment.root);
        }
        return;
      }
      state.environment = environment;
    });
    animate(state);
    return true;
  }

  function update(hostId, payloadJson) {
    const state = scenes.get(hostId);
    if (!state) {
      return;
    }

    let payload = { lists: [], selectedContainerId: null };
    try {
      payload = JSON.parse(payloadJson || '{"lists":[],"selectedContainerId":null}');
    } catch (_) {
      payload = { lists: [], selectedContainerId: null };
    }

    state.selectedContainerId = payload.selectedContainerId ?? null;
    const lists = Array.isArray(payload.lists) ? payload.lists : [];
    rebuildScene(state, lists);
  }

  function setInteractionBlocked(hostId, blocked) {
    const state = scenes.get(hostId);
    if (!state) {
      return;
    }

    state.interactionBlocked = Boolean(blocked);
    if (state.controls) {
      state.controls.enabled = !state.interactionBlocked;
    }
    state.host.style.pointerEvents = state.interactionBlocked ? 'none' : 'auto';
    if (state.interactionBlocked) {
      state.pointer.set(0, 0);
      state.host.style.cursor = 'default';
    }
  }

  function dispose(hostId) {
    const state = scenes.get(hostId);
    if (!state) {
      return;
    }

    cancelAnimationFrame(state.frame);
    state.host.removeEventListener('pointermove', state.onPointerMove);
    state.host.removeEventListener('pointerleave', state.onPointerLeave);
    state.host.removeEventListener('click', state.onClick);

    state.avatars.forEach((avatar) => disposeObject(avatar));
    disposeObject(state.starField);
    if (state.environment.root) {
      disposeObject(state.environment.root);
    }
    if (state.controls) {
      state.controls.dispose();
    }
    state.renderer.dispose();
    state.host.innerHTML = '';
    scenes.delete(hostId);
  }

  window.threeHomeScene = {
    init,
    update,
    setInteractionBlocked,
    dispose,
  };
})();
