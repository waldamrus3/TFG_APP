import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { clone as cloneSkeleton } from 'three/addons/utils/SkeletonUtils.js';

(() => {
  const scenes = new Map();
  const MODEL_URL = 'models/avatartest.glb';
  const ENVIRONMENT_MODEL_URL = 'models/bosqueBlanco.glb';
  const DOWN = new THREE.Vector3(0, -1, 0);
  const TEMP_DIRECTION = new THREE.Vector3();
  const WALK_SURFACE_PADDING = 0.7;
  const WALK_TARGET_ATTEMPTS = 18;
  const WALK_REACH_THRESHOLD = 0.22;
  const WALK_IDLE_MIN = 0.7;
  const WALK_IDLE_MAX = 2.2;
  const GROUND_PROBE_HEIGHT = 24;
  const GROUND_PROBE_DEPTH = 56;
  const ANIMATION_SMOOTHING = 7.5;
  let avatarTemplatePromise = null;
  let environmentTemplatePromise = null;

  function randomBetween(min, max) {
    return min + Math.random() * (max - min);
  }

  function damp(current, target, delta, smoothing = 8) {
    const t = 1 - Math.exp(-smoothing * delta);
    return THREE.MathUtils.lerp(current, target, t);
  }

  function dampAngle(current, target, delta, smoothing = 10) {
    const difference = Math.atan2(Math.sin(target - current), Math.cos(target - current));
    return current + difference * (1 - Math.exp(-smoothing * delta));
  }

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

  function createLabelSprite(title) {
    const canvas = document.createElement('canvas');
    canvas.width = 1024;
    canvas.height = 192;
    const ctx = canvas.getContext('2d');
    const safeTitle = (title || 'Contenedor').slice(0, 28);

    ctx.clearRect(0, 0, canvas.width, canvas.height);
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.font = '700 64px Arial';

    ctx.lineWidth = 12;
    ctx.strokeStyle = 'rgba(4, 10, 20, 0.82)';
    ctx.strokeText(safeTitle, canvas.width / 2, canvas.height / 2);

    ctx.fillStyle = '#eef4ff';
    ctx.fillText(safeTitle, canvas.width / 2, canvas.height / 2);

    const texture = new THREE.CanvasTexture(canvas);
    const material = new THREE.SpriteMaterial({
      map: texture,
      transparent: true,
      depthWrite: false,
    });
    const sprite = new THREE.Sprite(material);
    sprite.scale.set(2.9, 0.55, 1);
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
        (gltf) => resolve({
          scene: gltf.scene || null,
          animations: Array.isArray(gltf.animations) ? gltf.animations : [],
        }),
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
    if (!template || !template.scene) {
      return null;
    }

    return {
      scene: cloneSkeleton ? cloneSkeleton(template.scene) : template.scene.clone(true),
      animations: Array.isArray(template.animations) ? template.animations : [],
    };
  }

  function pickAnimationClip(animations, patterns) {
    if (!Array.isArray(animations) || animations.length === 0) {
      return null;
    }

    const matched = animations.find((clip) => patterns.some((pattern) => pattern.test(clip.name || '')));
    return matched || null;
  }

  function createAnimationController(sceneRoot, animations) {
    if (!sceneRoot || !Array.isArray(animations) || animations.length === 0) {
      return null;
    }

    const mixer = new THREE.AnimationMixer(sceneRoot);
    const walkClip = pickAnimationClip(animations, [
      /walk/i,
      /run/i,
      /jog/i,
      /move/i,
      /locomotion/i,
    ]) || animations[0];
    const idleClipCandidate = pickAnimationClip(animations, [
      /idle/i,
      /breath/i,
      /stand/i,
      /rest/i,
    ]);
    const idleClip = idleClipCandidate === walkClip ? null : idleClipCandidate;

    const walkAction = walkClip ? mixer.clipAction(walkClip) : null;
    const idleAction = idleClip ? mixer.clipAction(idleClip) : null;

    if (walkAction) {
      walkAction.play();
      walkAction.setLoop(THREE.LoopRepeat);
      walkAction.enabled = true;
      walkAction.setEffectiveWeight(idleAction ? 0 : 1);
    }

    if (idleAction) {
      idleAction.play();
      idleAction.setLoop(THREE.LoopRepeat);
      idleAction.enabled = true;
      idleAction.setEffectiveWeight(1);
    }

    return {
      mixer,
      walkAction,
      idleAction,
      walkWeight: idleAction ? 0 : 1,
      idleWeight: idleAction ? 1 : 0,
    };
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
    const scale = 0.01 / maxSide;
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
      return {
        node: createPlaceholderVisual(accent),
        animation: null,
      };
    }

    const visual = normalizeAvatarModel(modelClone.scene, accent, list.containerType);
    return {
      node: visual,
      animation: createAnimationController(modelClone.scene, modelClone.animations),
    };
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
      y: 0,
      z: Math.sin(angle) * radius * 0.62,
      angle,
      radius,
    };
  }

  function collectWalkableMeshes(root) {
    const meshes = [];
    if (!root) {
      return meshes;
    }

    root.traverse((child) => {
      if (child.isMesh) {
        meshes.push(child);
      }
    });

    return meshes;
  }

  function createEnvironmentNavigation(root) {
    if (!root) {
      return {
        bounds: null,
        walkableMeshes: [],
        maxProbeY: GROUND_PROBE_HEIGHT,
      };
    }

    const bounds = new THREE.Box3().setFromObject(root);
    return {
      bounds,
      walkableMeshes: collectWalkableMeshes(root),
      maxProbeY: bounds.max.y + GROUND_PROBE_HEIGHT,
    };
  }

  function sampleGround(state, x, z) {
    const meshes = state.environment.walkableMeshes || [];
    if (!meshes.length) {
      return null;
    }

    const originY = state.environment.maxProbeY || GROUND_PROBE_HEIGHT;
    state.groundRaycaster.set(new THREE.Vector3(x, originY, z), DOWN);
    state.groundRaycaster.far = GROUND_PROBE_DEPTH + originY;
    const hits = state.groundRaycaster.intersectObjects(meshes, true);
    const validHits = hits.filter((hit) => {
      if (!Number.isFinite(hit.point?.y) || !hit.face) {
        return false;
      }

      const worldNormal = hit.face.normal.clone().transformDirection(hit.object.matrixWorld);
      return worldNormal.y > 0.45;
    });

    if (!validHits.length) {
      return null;
    }

    return validHits.reduce((lowest, hit) => (hit.point.y < lowest.point.y ? hit : lowest));
  }

  function isInsideWalkBounds(state, x, z) {
    const bounds = state.environment.bounds;
    if (!bounds) {
      return true;
    }

    return x >= bounds.min.x + WALK_SURFACE_PADDING
      && x <= bounds.max.x - WALK_SURFACE_PADDING
      && z >= bounds.min.z + WALK_SURFACE_PADDING
      && z <= bounds.max.z - WALK_SURFACE_PADDING;
  }

  function createAvatarMotion(root, index) {
    return {
      anchor: new THREE.Vector3(root.userData.baseX || 0, root.userData.baseY || 0, root.userData.baseZ || 0),
      position: new THREE.Vector3(root.userData.baseX || 0, root.userData.baseY || 0, root.userData.baseZ || 0),
      target: null,
      idleTimer: randomBetween(0.25, 1.1) + index * 0.03,
      speed: randomBetween(0.75, 1.1),
      wanderRadius: 1.35 + (index % 3) * 0.45,
      moveBlend: 0,
    };
  }

  function snapAvatarToGround(state, avatar) {
    const motion = avatar.userData.motion;
    if (!motion) {
      return;
    }

    const x = motion.position.x;
    const z = motion.position.z;
    const groundHit = sampleGround(state, x, z);
    const y = groundHit ? groundHit.point.y : (avatar.userData.baseY || 0);
    motion.position.y = y;
    avatar.position.set(x, y, z);
  }

  function chooseAvatarTarget(state, avatar) {
    const motion = avatar.userData.motion;
    if (!motion) {
      return null;
    }

    for (let attempt = 0; attempt < WALK_TARGET_ATTEMPTS; attempt += 1) {
      const angle = Math.random() * Math.PI * 2;
      const distance = randomBetween(0.45, motion.wanderRadius);
      const targetX = motion.anchor.x + Math.cos(angle) * distance;
      const targetZ = motion.anchor.z + Math.sin(angle) * distance;

      if (!isInsideWalkBounds(state, targetX, targetZ)) {
        continue;
      }

      const groundHit = sampleGround(state, targetX, targetZ);
      if (!groundHit) {
        continue;
      }

      return new THREE.Vector3(targetX, groundHit.point.y, targetZ);
    }

    return null;
  }

  function updateAvatarAnimation(avatar, delta, isMoving) {
    const animation = avatar.userData.animation;
    if (!animation) {
      return;
    }

    animation.mixer.update(delta);

    if (animation.walkAction) {
      const targetWalkWeight = isMoving ? 1 : (animation.idleAction ? 0 : 0.18);
      animation.walkWeight = damp(animation.walkWeight, targetWalkWeight, delta, ANIMATION_SMOOTHING);
      animation.walkAction.setEffectiveWeight(animation.walkWeight);
      animation.walkAction.setEffectiveTimeScale(isMoving ? 1 : 0.25);
    }

    if (animation.idleAction) {
      const targetIdleWeight = isMoving ? 0 : 1;
      animation.idleWeight = damp(animation.idleWeight, targetIdleWeight, delta, ANIMATION_SMOOTHING);
      animation.idleAction.setEffectiveWeight(animation.idleWeight);
    }
  }

  function updateAvatarMotion(state, avatar, delta) {
    const motion = avatar.userData.motion;
    if (!motion) {
      return;
    }

    if (avatar.userData.listId === state.selectedContainerId) {
      motion.target = null;
      motion.idleTimer = Math.max(motion.idleTimer, 0.4);
      snapAvatarToGround(state, avatar);
      motion.moveBlend = damp(motion.moveBlend, 0, delta, ANIMATION_SMOOTHING);
      updateAvatarAnimation(avatar, delta, false);
      return;
    }

    if (!(state.environment.walkableMeshes || []).length) {
      updateAvatarAnimation(avatar, delta, false);
      return;
    }

    motion.idleTimer -= delta;

    if (motion.idleTimer <= 0 && !motion.target) {
      motion.target = chooseAvatarTarget(state, avatar);
      if (!motion.target) {
        motion.idleTimer = randomBetween(WALK_IDLE_MIN, WALK_IDLE_MAX);
      }
    }

    if (!motion.target) {
      snapAvatarToGround(state, avatar);
      motion.moveBlend = damp(motion.moveBlend, 0, delta, ANIMATION_SMOOTHING);
      updateAvatarAnimation(avatar, delta, false);
      return;
    }

    TEMP_DIRECTION.set(
      motion.target.x - motion.position.x,
      0,
      motion.target.z - motion.position.z
    );
    const distance = TEMP_DIRECTION.length();

    if (distance <= WALK_REACH_THRESHOLD) {
      motion.target = null;
      motion.idleTimer = randomBetween(WALK_IDLE_MIN, WALK_IDLE_MAX);
      motion.moveBlend = damp(motion.moveBlend, 0, delta, ANIMATION_SMOOTHING);
      snapAvatarToGround(state, avatar);
      updateAvatarAnimation(avatar, delta, false);
      return;
    }

    TEMP_DIRECTION.normalize();
    const step = Math.min(distance, motion.speed * delta);
    const candidateX = motion.position.x + TEMP_DIRECTION.x * step;
    const candidateZ = motion.position.z + TEMP_DIRECTION.z * step;

    if (!isInsideWalkBounds(state, candidateX, candidateZ)) {
      motion.target = null;
      motion.idleTimer = randomBetween(0.4, 1.2);
      motion.moveBlend = damp(motion.moveBlend, 0, delta, ANIMATION_SMOOTHING);
      snapAvatarToGround(state, avatar);
      updateAvatarAnimation(avatar, delta, false);
      return;
    }

    const groundHit = sampleGround(state, candidateX, candidateZ);
    if (!groundHit) {
      motion.target = null;
      motion.idleTimer = randomBetween(0.6, 1.4);
      motion.moveBlend = damp(motion.moveBlend, 0, delta, ANIMATION_SMOOTHING);
      snapAvatarToGround(state, avatar);
      updateAvatarAnimation(avatar, delta, false);
      return;
    }

    motion.position.set(candidateX, groundHit.point.y, candidateZ);
    avatar.position.copy(motion.position);

    const targetRotation = Math.atan2(TEMP_DIRECTION.x, TEMP_DIRECTION.z) + Math.PI;
    avatar.rotation.y = dampAngle(avatar.rotation.y, targetRotation, delta, 9);

    motion.moveBlend = damp(motion.moveBlend, 1, delta, ANIMATION_SMOOTHING);
    updateAvatarAnimation(avatar, delta, true);
  }

  function buildAvatarNode(list, index, total, template) {
    const accent = colorFromList(list);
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

    const avatarVisual = createAvatarVisual(list, template);
    avatarVisual.node.position.y = 0;
    root.add(avatarVisual.node);
    root.userData.avatarVisual = avatarVisual.node;
    root.userData.animation = avatarVisual.animation;

    const selectionCollider = new THREE.Mesh(
      new THREE.CapsuleGeometry(0.55, 1.9, 8, 16),
      new THREE.MeshBasicMaterial({
        transparent: true,
        opacity: 0,
        depthWrite: false,
      })
    );
    selectionCollider.position.set(0, 1.35, 0);
    selectionCollider.userData.pickCollider = true;
    root.add(selectionCollider);
    root.userData.selectionCollider = selectionCollider;

    const label = createLabelSprite(list.name);
    label.position.set(0, 3.55, 0);
    label.userData.ignoreSelection = true;
    root.add(label);
    root.userData.label = label;

    root.position.set(position.x, position.y, position.z);
    root.rotation.y = -position.angle + Math.PI / 2;
    root.userData.motion = createAvatarMotion(root, index);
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
      snapAvatarToGround(state, avatar);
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
    root.updateMatrixWorld(true);
    return {
      root,
      environmentModel,
      ...createEnvironmentNavigation(root),
    };
  }

  function pickAvatarRoot(state) {
    state.raycaster.setFromCamera(state.pointer, state.camera);
    const hits = state.raycaster.intersectObjects(state.avatarGroup.children, true);
    const validHit = hits.find((hit) => hit.object.userData.pickCollider)
      || hits.find((hit) => !hit.object.userData.ignoreSelection);
    return validHit ? validHit.object.userData.avatarRoot : null;
  }

  function updatePointerFromEvent(state, event) {
    const rect = state.host.getBoundingClientRect();
    state.pointer.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
    state.pointer.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;
  }

  function animate(state) {
    if (!scenes.has(state.hostId)) {
      return;
    }
    state.frame = requestAnimationFrame(() => animate(state));
    ensureSize(state);

    const delta = Math.min(state.clock.getDelta(), 0.05);
    const time = performance.now() * 0.001;
    state.starField.rotation.y = time * 0.018;

    state.avatars.forEach((avatar) => {
      updateAvatarMotion(state, avatar, delta);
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
      environment: {
        root: null,
        environmentModel: null,
        bounds: null,
        walkableMeshes: [],
        maxProbeY: GROUND_PROBE_HEIGHT,
      },
      pointer: new THREE.Vector2(),
      raycaster: new THREE.Raycaster(),
      groundRaycaster: new THREE.Raycaster(),
      width: 0,
      height: 0,
      frame: 0,
      clock: new THREE.Clock(),
      rebuildToken: 0,
      lastListsSignature: '',
      selectedContainerId: null,
      interactionBlocked: false,
      onPointerMove(event) {
        if (state.interactionBlocked) {
          host.style.cursor = 'default';
          return;
        }
        updatePointerFromEvent(state, event);
        const hovered = pickAvatarRoot(state);
        host.style.cursor = hovered ? 'pointer' : 'default';
      },
      onPointerLeave() {
        state.pointer.set(0, 0);
        host.style.cursor = 'default';
      },
      onClick(event) {
        if (state.interactionBlocked) {
          return;
        }
        updatePointerFromEvent(state, event);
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
      state.avatars.forEach((avatar) => snapAvatarToGround(state, avatar));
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
    const listsSignature = JSON.stringify(lists);
    if (listsSignature !== state.lastListsSignature) {
      state.lastListsSignature = listsSignature;
      rebuildScene(state, lists);
    }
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
