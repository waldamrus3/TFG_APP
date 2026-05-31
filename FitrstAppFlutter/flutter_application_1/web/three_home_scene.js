import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { clone as cloneSkeleton } from 'three/addons/utils/SkeletonUtils.js';

(() => {
  const scenes = new Map();
  const MODEL_URL = 'models/avatarMesh.glb';
  const ENVIRONMENT_MODEL_URL = 'models/Plaza.glb';
  const DOWN = new THREE.Vector3(0, -1, 0);
  const TEMP_DIRECTION = new THREE.Vector3();
  const TEMP_GROUND_ORIGIN = new THREE.Vector3();
  const TEMP_WORLD_NORMAL = new THREE.Vector3();
  const TEMP_CAMERA_OFFSET = new THREE.Vector3();
  const TEMP_CAMERA_TARGET = new THREE.Vector3();
  const WALK_SURFACE_PADDING = 0.7;
  const WALK_TARGET_ATTEMPTS = 18;
  const WALK_REACH_THRESHOLD = 0.22;
  const WALK_IDLE_MIN = 0.7;
  const WALK_IDLE_MAX = 2.2;
  const GROUND_PROBE_HEIGHT = 24;
  const GROUND_PROBE_DEPTH = 56;
  const ANIMATION_SMOOTHING = 7.5;
  const AVATAR_COLLIDER_RADIUS = 0.55;
  const AVATAR_COLLIDER_HEIGHT = 0.5;
  const AVATAR_COLLIDER_OFFSET_Y = 0.8;
  const AVATAR_LABEL_Y = 1.8;
  const DEFAULT_AVATAR_EMISSIVE_INTENSITY = 0.18;
  const AVATAR_COLLIDER_COLOR = 0x66e0ff;
  const AVATAR_SHIRT_MATERIAL_NAME = 'shirt';
  const DEFAULT_CAMERA_POSITION = Object.freeze({ x: 0, y: 1.8, z: 12.5 });
  const DEFAULT_CAMERA_TARGET = Object.freeze({ x: 0, y: 1.6, z: 0 });
  const CAMERA_FOCUS_DISTANCE = 3.25;
  const CAMERA_FOCUS_HEIGHT = 1.2;
  const CAMERA_FOCUS_TARGET_HEIGHT = 1.45;
  const CAMERA_FOCUS_SMOOTHING = 5.5;
  const AVATAR_FOCUS_ROTATION_SMOOTHING = 8.5;
  const DEFAULT_SCENE_PAYLOAD = Object.freeze({
    lists: [],
    selectedContainerId: null,
    isDarkMode: true,
  });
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

  function dampVector3(vector, target, delta, smoothing = 8) {
    vector.x = damp(vector.x, target.x, delta, smoothing);
    vector.y = damp(vector.y, target.y, delta, smoothing);
    vector.z = damp(vector.z, target.z, delta, smoothing);
    return vector;
  }

  function setVector3(vector, coords) {
    vector.set(coords.x, coords.y, coords.z);
    return vector;
  }

  function createDefaultCameraPosition() {
    return new THREE.Vector3(
      DEFAULT_CAMERA_POSITION.x,
      DEFAULT_CAMERA_POSITION.y,
      DEFAULT_CAMERA_POSITION.z
    );
  }

  function createDefaultCameraTarget() {
    return new THREE.Vector3(
      DEFAULT_CAMERA_TARGET.x,
      DEFAULT_CAMERA_TARGET.y,
      DEFAULT_CAMERA_TARGET.z
    );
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
    const resolvedHexColor = colorFromHex(list.colorHex);
    if (resolvedHexColor !== null) {
      return resolvedHexColor;
    }

    return list.colorId ? colorFromId(list.colorId) : colorFromName(list.color);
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

  function createAvatarLabel(title) {
    const label = createLabelSprite(title);
    label.position.set(0, AVATAR_LABEL_Y, 0);
    label.userData.ignoreSelection = true;
    return label;
  }

  function disposeMaterial(material) {
    if (!material) return;
    if (material.map) {
      material.map.dispose();
    }
    material.dispose();
  }

  function forEachMaterial(materialOrMaterials, callback) {
    if (!materialOrMaterials) {
      return;
    }

    const materials = Array.isArray(materialOrMaterials)
      ? materialOrMaterials
      : [materialOrMaterials];

    materials.forEach((material) => {
      if (material) {
        callback(material);
      }
    });
  }

  function disposeObject(object) {
    object.traverse((child) => {
      if (child.geometry) {
        child.geometry.dispose();
      }
      forEachMaterial(child.material, disposeMaterial);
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
    group.userData.halo = halo;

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

  function pickDifferentAnimationClip(animations, excludedClip) {
    if (!Array.isArray(animations) || animations.length === 0) {
      return null;
    }

    return animations.find((clip) => clip !== excludedClip) || null;
  }

  function createAnimationController(sceneRoot, animations) {
    if (!sceneRoot || !Array.isArray(animations) || animations.length === 0) {
      return null;
    }

    const mixer = new THREE.AnimationMixer(sceneRoot);
    const walkClipCandidate = pickAnimationClip(animations, [
      /walk/i,
      /walking/i,
      /walkcycle/i,
      /run/i,
      /jog/i,
      /move/i,
      /locomotion/i,
      /stride/i,
    ]);
    const idleClipCandidate = pickAnimationClip(animations, [
      /idle/i,
      /idlepose/i,
      /breath/i,
      /stand/i,
      /rest/i,
      /waiting/i,
    ]);

    let walkClip = walkClipCandidate;
    let idleClip = idleClipCandidate;

    if (!walkClip && idleClip) {
      walkClip = pickDifferentAnimationClip(animations, idleClip);
    }

    if (!idleClip && walkClip) {
      idleClip = pickDifferentAnimationClip(animations, walkClip);
    }

    if (!walkClip && !idleClip) {
      idleClip = animations[0] || null;
      walkClip = animations[1] || animations[0] || null;
    } else if (!walkClip) {
      walkClip = idleClip;
    } else if (!idleClip) {
      idleClip = walkClip;
    }

    if (idleClip === walkClip && animations.length > 1) {
      const fallbackDifferent = pickDifferentAnimationClip(animations, idleClip);
      if (walkClipCandidate) {
        idleClip = fallbackDifferent || idleClip;
      } else {
        walkClip = fallbackDifferent || walkClip;
      }
    }

    if (idleClip === walkClip) {
      idleClip = null;
    }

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

  function cloneMeshMaterials(mesh) {
    if (!mesh?.material) {
      return;
    }

    if (Array.isArray(mesh.material)) {
      mesh.material = mesh.material.map((material) => (material ? material.clone() : material));
      return;
    }

    mesh.material = mesh.material.clone();
  }

  function createSelectionCollider() {
    const collider = new THREE.Mesh(
      new THREE.CapsuleGeometry(AVATAR_COLLIDER_RADIUS, AVATAR_COLLIDER_HEIGHT, 8, 16),
      new THREE.MeshBasicMaterial({
        color: AVATAR_COLLIDER_COLOR,
        transparent: true,
        opacity: 0,
        depthWrite: false,
      })
    );
    collider.position.set(0, AVATAR_COLLIDER_OFFSET_Y, 0);
    collider.userData.pickCollider = true;
    return collider;
  }

  function normalizeModelWrapper(wrapper, getScale, groundOffset) {
    const initialSize = new THREE.Vector3();
    new THREE.Box3().setFromObject(wrapper).getSize(initialSize);

    wrapper.scale.setScalar(getScale(initialSize));

    const scaledBounds = new THREE.Box3().setFromObject(wrapper);
    const scaledCenter = scaledBounds.getCenter(new THREE.Vector3());
    wrapper.position.set(-scaledCenter.x, 0, -scaledCenter.z);

    const groundedBounds = new THREE.Box3().setFromObject(wrapper);
    wrapper.position.y = -groundedBounds.min.y + groundOffset;
  }

  function applyCommonMeshSettings(mesh) {
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    mesh.frustumCulled = false;
  }

  function normalizeAvatarModel(model, accent, containerType) {
    const wrapper = new THREE.Group();
    wrapper.add(model);
    normalizeModelWrapper(
      wrapper,
      (size) => 0.015 / (Math.max(size.x, size.y, size.z) || 1),
      0.2
    );

    model.rotation.y = containerType === 'notes' ? 0.35 : 0;

    model.traverse((child) => {
      if (!child.isMesh) {
        return;
      }

      cloneMeshMaterials(child);
      applyCommonMeshSettings(child);

      forEachMaterial(child.material, (material) => {
        if (!material) {
          return;
        }

        material.roughness = 'roughness' in material ? Math.min(material.roughness, 0.55) : material.roughness;
        material.metalness = 'metalness' in material ? Math.max(material.metalness, 0.2) : material.metalness;

        if ((material.name || '').toLowerCase() === AVATAR_SHIRT_MATERIAL_NAME) {
          if ('color' in material && material.color) {
            material.color.setHex(accent);
          }
        }

        if ('emissive' in material) {
          material.emissive = new THREE.Color(accent);
          material.emissiveIntensity = DEFAULT_AVATAR_EMISSIVE_INTENSITY;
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
    normalizeModelWrapper(
      wrapper,
      (size) => 16 / (Math.max(size.x, size.z) || 1),
      -0.18
    );

    model.traverse((child) => {
      if (!child.isMesh) {
        return;
      }

      applyCommonMeshSettings(child);

      forEachMaterial(child.material, (material) => {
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
    TEMP_GROUND_ORIGIN.set(x, originY, z);
    state.groundRaycaster.set(TEMP_GROUND_ORIGIN, DOWN);
    state.groundRaycaster.far = GROUND_PROBE_DEPTH + originY;
    const hits = state.groundRaycaster.intersectObjects(meshes, true);
    let nearestGroundHit = null;

    hits.forEach((hit) => {
      if (!Number.isFinite(hit.point?.y) || !hit.face) {
        return;
      }

      TEMP_WORLD_NORMAL.copy(hit.face.normal).transformDirection(hit.object.matrixWorld);
      if (TEMP_WORLD_NORMAL.y <= 0.45) {
        return;
      }

      if (!nearestGroundHit || hit.point.y < nearestGroundHit.point.y) {
        nearestGroundHit = hit;
      }
    });

    return nearestGroundHit;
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

  function settleAvatarMotion(state, avatar, delta, nextIdleTimer = null) {
    const motion = avatar.userData.motion;
    if (!motion) {
      return;
    }

    motion.target = null;
    if (nextIdleTimer !== null) {
      motion.idleTimer = nextIdleTimer;
    }
    motion.moveBlend = damp(motion.moveBlend, 0, delta, ANIMATION_SMOOTHING);
    snapAvatarToGround(state, avatar);
    updateAvatarAnimation(avatar, delta, false);
  }

  function updateSelectedAvatarPose(state, avatar, delta) {
    TEMP_DIRECTION.set(
      state.camera.position.x - avatar.position.x,
      0,
      state.camera.position.z - avatar.position.z
    );

    if (TEMP_DIRECTION.lengthSq() <= 0.0001) {
      return;
    }

    const targetRotation = Math.atan2(TEMP_DIRECTION.x, TEMP_DIRECTION.z);
    avatar.rotation.y = dampAngle(
      avatar.rotation.y,
      targetRotation,
      delta,
      AVATAR_FOCUS_ROTATION_SMOOTHING
    );
  }

  function updateAvatarMotion(state, avatar, delta) {
    const motion = avatar.userData.motion;
    if (!motion) {
      return;
    }

    if (avatar.userData.listId === state.selectedContainerId) {
      motion.idleTimer = Math.max(motion.idleTimer, 0.4);
      settleAvatarMotion(state, avatar, delta);
      updateSelectedAvatarPose(state, avatar, delta);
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
      settleAvatarMotion(state, avatar, delta);
      return;
    }

    TEMP_DIRECTION.set(
      motion.target.x - motion.position.x,
      0,
      motion.target.z - motion.position.z
    );
    const distance = TEMP_DIRECTION.length();

    if (distance <= WALK_REACH_THRESHOLD) {
      settleAvatarMotion(state, avatar, delta, randomBetween(WALK_IDLE_MIN, WALK_IDLE_MAX));
      return;
    }

    TEMP_DIRECTION.normalize();
    const step = Math.min(distance, motion.speed * delta);
    const candidateX = motion.position.x + TEMP_DIRECTION.x * step;
    const candidateZ = motion.position.z + TEMP_DIRECTION.z * step;

    if (!isInsideWalkBounds(state, candidateX, candidateZ)) {
      settleAvatarMotion(state, avatar, delta, randomBetween(0.4, 1.2));
      return;
    }

    const groundHit = sampleGround(state, candidateX, candidateZ);
    if (!groundHit) {
      settleAvatarMotion(state, avatar, delta, randomBetween(0.6, 1.4));
      return;
    }

    motion.position.set(candidateX, groundHit.point.y, candidateZ);
    avatar.position.copy(motion.position);

    const targetRotation = Math.atan2(TEMP_DIRECTION.x, TEMP_DIRECTION.z);
    avatar.rotation.y = dampAngle(avatar.rotation.y, targetRotation, delta, 9);

    motion.moveBlend = damp(motion.moveBlend, 1, delta, ANIMATION_SMOOTHING);
    updateAvatarAnimation(avatar, delta, true);
  }

  function buildAvatarNode(list, index, total, template) {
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
    root.userData.halo = avatarVisual.node.userData?.halo || null;

    const selectionCollider = createSelectionCollider();
    root.add(selectionCollider);
    root.userData.selectionCollider = selectionCollider;

    const label = createAvatarLabel(list.name);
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

  function updateAvatarLabel(avatar, name) {
    const previousLabel = avatar.userData.label;
    if (previousLabel) {
      avatar.remove(previousLabel);
      disposeObject(previousLabel);
    }

    const label = createAvatarLabel(name);
    avatar.add(label);
    avatar.userData.label = label;
    label.userData.avatarRoot = avatar;
  }

  function getAvatarAppearanceSignature(list) {
    return JSON.stringify({
      colorId: list?.colorId ?? null,
      colorHex: list?.colorHex ?? null,
      color: list?.color ?? null,
      containerType: list?.containerType ?? null,
    });
  }

  function copyAvatarMotion(targetAvatar, sourceAvatar) {
    const targetMotion = targetAvatar?.userData?.motion;
    const sourceMotion = sourceAvatar?.userData?.motion;
    if (!targetMotion || !sourceMotion) {
      return;
    }

    targetMotion.anchor.copy(sourceMotion.anchor);
    targetMotion.position.copy(sourceMotion.position);
    targetMotion.target = sourceMotion.target ? sourceMotion.target.clone() : null;
    targetMotion.idleTimer = sourceMotion.idleTimer;
    targetMotion.speed = sourceMotion.speed;
    targetMotion.wanderRadius = sourceMotion.wanderRadius;
    targetMotion.moveBlend = sourceMotion.moveBlend;
  }

  function replaceAvatarNode(state, avatar, list, index, total, template) {
    const replacement = buildAvatarNode(list, index, total, template);
    replacement.position.copy(avatar.position);
    replacement.rotation.copy(avatar.rotation);

    replacement.userData.baseAngle = avatar.userData.baseAngle;
    replacement.userData.baseX = avatar.userData.baseX;
    replacement.userData.baseY = avatar.userData.baseY;
    replacement.userData.baseZ = avatar.userData.baseZ;
    replacement.userData.floatOffset = avatar.userData.floatOffset;

    copyAvatarMotion(replacement, avatar);
    if (replacement.userData.motion) {
      replacement.position.copy(replacement.userData.motion.position);
    }

    setAvatarColliderVisibility(replacement, state.showAvatarColliders);
    state.avatarGroup.add(replacement);
    state.avatarGroup.remove(avatar);
    disposeObject(avatar);
    return replacement;
  }

  function syncAvatarNode(state, avatar, list, index, total, template) {
    const previousList = avatar.userData.taskList || {};
    const appearanceChanged = getAvatarAppearanceSignature(previousList)
      !== getAvatarAppearanceSignature(list);

    if (appearanceChanged) {
      return replaceAvatarNode(state, avatar, list, index, total, template);
    }

    avatar.userData.taskList = list;
    if ((previousList.name || '') !== (list.name || '')) {
      updateAvatarLabel(avatar, list.name);
    }

    return avatar;
  }

  async function rebuildScene(state, lists) {
    const token = ++state.rebuildToken;
    const template = await loadAvatarTemplate();
    if (!scenes.has(state.hostId) || state.rebuildToken !== token) {
      return;
    }

    const avatarsById = new Map(
      state.avatars.map((avatar) => [avatar.userData.listId, avatar])
    );
    const nextAvatars = [];

    lists.forEach((list, index) => {
      const existingAvatar = avatarsById.get(list.id);
      if (existingAvatar) {
        avatarsById.delete(list.id);
        const syncedAvatar = syncAvatarNode(
          state,
          existingAvatar,
          list,
          index,
          lists.length,
          template
        );
        nextAvatars.push(syncedAvatar);
        return;
      }

      const avatar = buildAvatarNode(list, index, lists.length, template);
      nextAvatars.push(avatar);
      state.avatarGroup.add(avatar);
      setAvatarColliderVisibility(avatar, state.showAvatarColliders);
      snapAvatarToGround(state, avatar);
    });

    avatarsById.forEach((avatar) => {
      state.avatarGroup.remove(avatar);
      disposeObject(avatar);
    });

    state.avatars = nextAvatars;
    refreshSelectionStyles(state, true);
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

  function applyAvatarSelection(avatar, isSelected, force = false) {
    if (!avatar) return;
    if (!force && avatar.userData.isSelected === isSelected) {
      return;
    }

    avatar.userData.isSelected = isSelected;
  }

  function refreshSelectionStyles(state, force = false) {
    const selectedContainerId = state.selectedContainerId ?? null;
    if (!force && state.lastSelectedContainerId === selectedContainerId) {
      return;
    }

    state.lastSelectedContainerId = selectedContainerId;
    state.avatars.forEach((avatar) => {
      applyAvatarSelection(avatar, avatar.userData.listId === selectedContainerId, force);
    });
  }

  function setAvatarColliderVisibility(avatar, isVisible) {
    const collider = avatar?.userData?.selectionCollider;
    const material = collider?.material;
    if (!material) {
      return;
    }

    material.color.setHex(AVATAR_COLLIDER_COLOR);
    material.opacity = isVisible ? 0.3 : 0;
  }

  function updateAvatarColliderVisibility(state) {
    state.avatars.forEach((avatar) => {
      setAvatarColliderVisibility(avatar, state.showAvatarColliders);
    });
  }

  function createSkyDome() {
    return new THREE.Mesh(
      new THREE.SphereGeometry(70, 32, 20),
      new THREE.ShaderMaterial({
        side: THREE.BackSide,
        depthWrite: false,
        uniforms: {
          topColor: { value: new THREE.Color(0x0b1830) },
          bottomColor: { value: new THREE.Color(0x030712) },
          offset: { value: 6 },
          exponent: { value: 0.8 },
        },
        vertexShader: `
          varying vec3 vWorldPosition;
          void main() {
            vec4 worldPosition = modelMatrix * vec4(position, 1.0);
            vWorldPosition = worldPosition.xyz;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
          }
        `,
        fragmentShader: `
          uniform vec3 topColor;
          uniform vec3 bottomColor;
          uniform float offset;
          uniform float exponent;
          varying vec3 vWorldPosition;
          void main() {
            float h = normalize(vWorldPosition + offset).y;
            float mixValue = max(pow(max(h, 0.0), exponent), 0.0);
            gl_FragColor = vec4(mix(bottomColor, topColor, mixValue), 1.0);
          }
        `,
      })
    );
  }

  function getSceneTheme(isDarkMode) {
    if (isDarkMode) {
      return {
        background: 0x030712,
        fog: 0x030712,
        skyTop: 0x10213f,
        skyBottom: 0x030712,
        ambientIntensity: 0.8,
        hemiSky: 0x7eb2ff,
        hemiGround: 0x050816,
        hemiIntensity: 1.1,
        keyIntensity: 2.1,
        fillIntensity: 2.8,
      };
    }

    return {
      background: 0xcfeeff,
      fog: 0xd7f1ff,
      skyTop: 0x73c8ff,
      skyBottom: 0xf2fbff,
      ambientIntensity: 1.15,
      hemiSky: 0xdaf4ff,
      hemiGround: 0xbfd7c3,
      hemiIntensity: 1.35,
      keyIntensity: 2.6,
      fillIntensity: 1.35,
    };
  }

  function applySceneTheme(state, isDarkMode) {
    const nextIsDarkMode = Boolean(isDarkMode);
    if (state.hasAppliedTheme && state.isDarkMode === nextIsDarkMode) {
      return;
    }

    state.isDarkMode = nextIsDarkMode;
    state.hasAppliedTheme = true;
    const theme = getSceneTheme(state.isDarkMode);

    state.scene.background = new THREE.Color(theme.background);
    state.scene.fog.color.setHex(theme.fog);

    if (state.skyDome?.material?.uniforms) {
      state.skyDome.material.uniforms.topColor.value.setHex(theme.skyTop);
      state.skyDome.material.uniforms.bottomColor.value.setHex(theme.skyBottom);
    }

    if (state.ambientLight) {
      state.ambientLight.intensity = theme.ambientIntensity;
    }

    if (state.hemiLight) {
      state.hemiLight.color.setHex(theme.hemiSky);
      state.hemiLight.groundColor.setHex(theme.hemiGround);
      state.hemiLight.intensity = theme.hemiIntensity;
    }

    if (state.keyLight) {
      state.keyLight.intensity = theme.keyIntensity;
    }

    if (state.fillLight) {
      state.fillLight.intensity = theme.fillIntensity;
    }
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

  function dispatchSelectionEvent(state, containerId) {
    window.dispatchEvent(
      new CustomEvent('three-home-select', {
        detail: {
          hostId: state.hostId,
          containerId,
        },
      })
    );
  }

  function selectAvatar(state, avatar) {
    const containerId = avatar?.userData?.listId ?? null;
    setSelectedContainer(state, containerId);
    dispatchSelectionEvent(state, containerId);
  }

  function setSelectedContainer(state, containerId) {
    state.selectedContainerId = containerId ?? null;
    refreshSelectionStyles(state);
  }

  function updatePointerFromEvent(state, event) {
    const rect = state.host.getBoundingClientRect();
    state.pointer.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
    state.pointer.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;
  }

  function parseScenePayload(payloadJson) {
    if (!payloadJson) {
      return { ...DEFAULT_SCENE_PAYLOAD };
    }

    try {
      return {
        ...DEFAULT_SCENE_PAYLOAD,
        ...JSON.parse(payloadJson),
      };
    } catch (_) {
      return { ...DEFAULT_SCENE_PAYLOAD };
    }
  }

  function getAvatarByContainerId(state, containerId) {
    if (containerId === null || containerId === undefined) {
      return null;
    }

    return state.avatars.find((avatar) => avatar.userData.listId === containerId) || null;
  }

  function getAvatarFocusPoint(avatar, target = new THREE.Vector3()) {
    avatar.getWorldPosition(target);
    target.y += CAMERA_FOCUS_TARGET_HEIGHT;
    return target;
  }

  function copyControlsTargetOrDefault(state, target) {
    if (state.controls) {
      target.copy(state.controls.target);
      return target;
    }

    return setVector3(target, DEFAULT_CAMERA_TARGET);
  }

  function updateCameraLookTarget(state, target, delta) {
    if (state.controls) {
      dampVector3(state.controls.target, target, delta, CAMERA_FOCUS_SMOOTHING);
      return;
    }

    state.camera.lookAt(target);
  }

  function applyDefaultFreeCameraDrift(state) {
    state.camera.position.x += ((state.pointer.x * 1.1) - state.camera.position.x) * 0.035;
    state.camera.position.y += ((DEFAULT_CAMERA_POSITION.y + state.pointer.y * 0.9) - state.camera.position.y) * 0.035;
    state.camera.lookAt(
      DEFAULT_CAMERA_TARGET.x,
      DEFAULT_CAMERA_TARGET.y,
      DEFAULT_CAMERA_TARGET.z
    );
  }

  function setFocusControlsLocked(state, locked) {
    if (!state.controls) {
      return;
    }

    state.controls.enableRotate = !locked;
    state.controls.enableZoom = !locked;
  }

  function updateCameraFocus(state, delta) {
    const focus = state.cameraFocus;
    const selectedAvatar = getAvatarByContainerId(state, state.selectedContainerId);

    if (selectedAvatar) {
      if (!focus.isActive) {
        focus.restorePosition.copy(state.camera.position);
        copyControlsTargetOrDefault(state, focus.restoreTarget);
      }

      if (!focus.isActive || focus.selectedAvatarId !== selectedAvatar.userData.listId) {
        getAvatarFocusPoint(selectedAvatar, TEMP_CAMERA_TARGET);
        TEMP_CAMERA_OFFSET.set(
          state.camera.position.x - TEMP_CAMERA_TARGET.x,
          0,
          state.camera.position.z - TEMP_CAMERA_TARGET.z
        );

        if (TEMP_CAMERA_OFFSET.lengthSq() <= 0.0001) {
          TEMP_CAMERA_OFFSET.set(0, 0, 1);
        }

        TEMP_CAMERA_OFFSET.normalize().multiplyScalar(CAMERA_FOCUS_DISTANCE);
        focus.offset.set(
          TEMP_CAMERA_OFFSET.x,
          CAMERA_FOCUS_HEIGHT,
          TEMP_CAMERA_OFFSET.z
        );
      }

      focus.isActive = true;
      focus.selectedAvatarId = selectedAvatar.userData.listId;
      getAvatarFocusPoint(selectedAvatar, focus.target);
      focus.position.copy(focus.target).add(focus.offset);
      setFocusControlsLocked(state, true);
      dampVector3(state.camera.position, focus.position, delta, CAMERA_FOCUS_SMOOTHING);
      updateCameraLookTarget(state, focus.target, delta);
      return;
    }

    if (!focus.isActive) {
      setFocusControlsLocked(state, false);
      return;
    }

    focus.selectedAvatarId = null;
    dampVector3(state.camera.position, focus.restorePosition, delta, CAMERA_FOCUS_SMOOTHING);
    updateCameraLookTarget(state, focus.restoreTarget, delta);

    const isRestored = state.camera.position.distanceToSquared(focus.restorePosition) < 0.0008
      && (!state.controls || state.controls.target.distanceToSquared(focus.restoreTarget) < 0.0008);

    if (!isRestored) {
      return;
    }

    focus.isActive = false;
    setFocusControlsLocked(state, false);
    state.camera.position.copy(focus.restorePosition);
    if (state.controls) {
      state.controls.target.copy(focus.restoreTarget);
    } else {
      state.camera.lookAt(focus.restoreTarget);
    }
  }

  function animate(state) {
    if (!scenes.has(state.hostId)) {
      return;
    }
    state.frame = requestAnimationFrame(() => animate(state));
    ensureSize(state);

    const delta = Math.min(state.clock.getDelta(), 0.05);
    const time = performance.now() * 0.001;
    state.avatars.forEach((avatar) => {
      updateAvatarMotion(state, avatar, delta);
      if (avatar.userData.halo) {
        avatar.userData.halo.rotation.z = time * 0.5;
      }
    });

    updateCameraFocus(state, delta);

    if (state.controls) {
      state.controls.update();
    } else {
      applyDefaultFreeCameraDrift(state);
    }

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
    setVector3(camera.position, DEFAULT_CAMERA_POSITION);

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

    const skyDome = createSkyDome();
    scene.add(skyDome);

    const avatarGroup = new THREE.Group();
    scene.add(avatarGroup);

    const state = {
      hostId,
      host,
      scene,
      camera,
      controls,
      renderer,
      isDarkMode: null,
      hasAppliedTheme: false,
      ambientLight: ambient,
      hemiLight: hemi,
      keyLight: key,
      fillLight: fill,
      skyDome,
      avatarGroup,
      avatars: [],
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
      lastSelectedContainerId: undefined,
      cameraFocus: {
        isActive: false,
        selectedAvatarId: null,
        target: createDefaultCameraTarget(),
        position: createDefaultCameraPosition(),
        offset: new THREE.Vector3(0, CAMERA_FOCUS_HEIGHT, CAMERA_FOCUS_DISTANCE),
        restorePosition: camera.position.clone(),
        restoreTarget: controls ? controls.target.clone() : createDefaultCameraTarget(),
      },
      interactionBlocked: false,
      showAvatarColliders: false,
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
        selectAvatar(state, avatar);
      },
      // onKeyDown(event) {
      //   if ((event.key || '').toLowerCase() !== 'c' || event.repeat) {
      //     return;
      //   }

      //   state.showAvatarColliders = !state.showAvatarColliders;
      //   updateAvatarColliderVisibility(state);
      // },
    };

    applySceneTheme(state, true);
    refreshSelectionStyles(state, true);

    host.addEventListener('pointermove', state.onPointerMove);
    host.addEventListener('pointerleave', state.onPointerLeave);
    host.addEventListener('click', state.onClick);
    window.addEventListener('keydown', state.onKeyDown);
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

    const payload = parseScenePayload(payloadJson);

    applySceneTheme(state, payload.isDarkMode);
    setSelectedContainer(state, payload.selectedContainerId);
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
    window.removeEventListener('keydown', state.onKeyDown);

    state.avatars.forEach((avatar) => disposeObject(avatar));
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
