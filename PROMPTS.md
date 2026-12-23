# PROMPTS.md — Recetario de Prompts Simples para Unity + Pipeline 3D

No necesitas escribir párrafos largos. Con las **24 skills** instaladas, una sola frase clara activa la arquitectura, el pipeline 3D y las validaciones correctas.

## La fórmula de 1 línea

```text
[Acción] + [Género, asset o sistema] + [2 detalles clave]
```

---

## Receta 1: Platformer 2D completo en 5 prompts

1. *"Crea un platformer 2D en Unity 6 estilo Celeste con salto responsivo, coyote time, doble salto y meta de nivel."*
2. *"Genera un menú `Tools/GameSetup/Build Vertical Slice` que cree los prefabs, plataformas, pinchos, cámara Cinemachine con límites y registre la escena."*
3. *"Añade un HUD en UI Toolkit con vidas, contador de gemas y menú de pausa con navegación por teclado y mando."*
4. *"Agrega `SoundCueSO` con pool de `AudioSource`, squash & stretch al saltar/aterrizar y hit-flash + hitstop breve al recibir daño."*
5. *"Agrega tests EditMode para las reglas de checkpoint/puntuación y un `BuildAutomation.cs` para exportar Windows 64 y WebGL."*

---

## Receta 2: Action Roguelike Top-Down 2D procedural en 5 prompts

1. *"Planifica un roguelike top-down 2D en Unity 6 con dungeons generados por semilla, oleadas y game over rápido."*
2. *"Crea un generador BSP determinista en C# puro con salas conectadas y test de conectividad en EditMode."*
3. *"Implementa movimiento top-down con dash e i-frames, `HealthComponent` y proyectiles con `ObjectPool<T>`."*
4. *"Crea una FSM modular para enemigos y un `WaveSpawner` configurable por ScriptableObject."*
5. *"Optimiza spawns/colisiones (`NonAlloc`), añade screen shake y shader URP de dissolve al morir."*

---

## Receta 3: Acción 3D en Tercera Persona (TPS) en 5 prompts

1. *"Crea el MVP de un juego de acción 3D en tercera persona en Unity 6 URP con combate cuerpo a cuerpo."*
2. *"Configura `InputReaderSO` con teclado/mando, cámara orbital Cinemachine 3 y `ThirdPersonController`."*
3. *"Implementa `MeleeHitbox3D` (`OverlapSphereNonAlloc`), `IDamageable` y enemigos con `NavMeshAgent` y cono de visión."*
4. *"Crea un Editor builder para armar la arena 3D, añade iluminación con APV y `Global Volume` ACES + hitstop."*
5. *"Añade guardado JSON atómico, `.gitignore` + Git LFS y workflow de GitHub Actions."*

---

## Receta 4: Juego 3D Realista / Hiperrealista (MPFB 2 + Blender MCP + Tripo/Meshy) en 6 prompts

1. **Personaje principal realista**
   > *"Crea un personaje humano hiperrealista en Blender con **MPFB 2**, material y rig **`GameEngine`**, y prepara su **Export Copy** con visemes faciales."*
2. **Props y entorno vía IA + CC0**
   > *"Genera con **Tripo/Meshy** (o busca CC0 en Poly Haven vía Blender MCP) 3 props medievales game-ready sin sombras horneadas."*
3. **Limpieza y LODs en Blender**
   > *"Limpia esos modelos en Blender con `bpy`: escala en metros, pivote en la base, máximo 6,000 triángulos y genera `LOD0/LOD1/LOD2` + `_Collider`."*
4. **Importación automática en Unity 6**
   > *"Exporta el personaje y props de Blender a Unity 6 (FBX/GLB) y crea un `AssetPostprocessor` que active `Humanoid`, `Lightmap UVs` y colliders convexos."*
5. **Animaciones e iluminación cinematográfica**
   > *"Conecta mi personaje MPFB 2 a un `Animator` con Blend Tree (`Mixamo` retarget), `LookAt` IK y configura iluminación **APV** + piel URP/HDRP SSS."*
6. **Pulido narrativo y release**
   > *"Añade diálogos con opciones, misiones guardables en JSON, español/inglés en caliente y verifica el proyecto con `doctor`."*

---

## Prompts rápidos por tarea

| Necesidad | Prompt listo para copiar |
| --- | --- |
| **Generar prop con Tripo/Meshy** | `"Genera con Tripo o Meshy una espada sci-fi game-ready sin pedestal ni sombras horneadas y tráela a Blender."` |
| **Limpiar malla IA en Blender** | `"Limpia esta malla en Blender con bpy: Apply Transforms, pivote en Z=0, decimate a 4k tris y LOD0/LOD1/LOD2."` |
| **Crear humano hiperrealista** | `"Prepara un humano realista con MPFB 2 usando material GameEngine, rig GameEngine y Export Copy hacia Unity."` |
| **Exportar Blender → Unity** | `"Exporta esta colección en FBX/GLB sin rotación -90° ni escala 100 y convierte Roughness a Smoothness."` |
| **Animaciones + IK** | `"Crea CharacterAnimatorBridge con hashes cacheados y añade Two-Bone IK de mano con Animation Rigging."` |
| **Iluminación Unity 6** | `"Audita la iluminación de esta escena URP y configura Adaptive Probe Volumes (APV) + ACES Bloom sutil."` |
| **Diálogos y misiones** | `"Crea DialogueSO y QuestTracker en C# puro integrados con IInteractable e ISaveable."` |
| **Mapas por semilla** | `"Implementa un generador de dungeon BSP determinista por seed con System.Random en C# puro."` |
| **Multijugador NGO 2.x** | `"Sincroniza vida y daño con autoridad de servidor usando Netcode 2 (NetworkVariable y [Rpc(SendTo.Server)])."` |
| **Idiomas y accesibilidad** | `"Añade localización español/inglés, subtítulos, escala de texto y remapeo de teclas del Input System."` |
| **Quitar tirones de FPS** | `"Revisa estos scripts buscando GC Alloc en Update, LINQ o GetComponent repetido y reescríbelos."` |
| **Compilar desde CI/CD** | `"Añade BuildAutomation.cs para Android AAB y PC, más un workflow game-ci en GitHub Actions."` |

---

## Consejo para agentes web (ChatGPT / Claude.ai / Gemini Web)

```bash
# Todo el repositorio (24 skills)
npx --allow-git=all github:bairongh36-del/unity-agent-skills export --all --include-references --output prompt-pack.md

# O solo el pipeline 3D (Tripo/Meshy + Blender + MPFB 2 + Import)
npx --allow-git=all github:bairongh36-del/unity-agent-skills export --category 3d-pipeline --include-references --output 3d-pack.md
```
