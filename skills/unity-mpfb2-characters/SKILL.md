---
name: unity-mpfb2-characters
description: >-
  Crea personajes humanos realistas e hiperrealistas en Blender usando la extensión MPFB 2 (MakeHuman Plugin For Blender 2) y los prepara para Unity 6 Humanoid Mecanim (rig GameEngine o Mixamo Unity, material PBR GameEngine, Export Copy, proxies, visemes y piel URP/HDRP SSS). Úsala cuando el usuario pida crear humanos realistas, avatares, NPCs o personajes hiperrealistas con MPFB 2 (MPFB2, MakeHuman, realistic human, hyperrealistic character, Humanoid rig, Blender).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "3d-pipeline"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity MPFB 2 Characters

Genera **humanos realistas e hiperrealistas listos para producción en Unity 6** con la extensión oficial **MPFB 2** en Blender 4.2+ (código GPLv3, assets núcleo **CC0** comerciales).

## Prompts simples que activan esta skill

- "Crea un personaje humano hiperrealista con MPFB 2 en Blender y prepáralo para Unity 6."
- "Configura un NPC realista de MPFB 2 con rig GameEngine y animaciones de Mixamo."
- "Prepara un Export Copy de MPFB 2 conservando blendshapes faciales (visemes) para lip-sync."
- "Export an MPFB2 Blender character with PBR skin, eyes, and hair to Unity HDRP or URP."

## Reglas de oro (MPFB 2 → Unity 6)

1. **Extensión oficial en Blender 4.2+**: instala MPFB 2 desde `Edit → Preferences → Get Extensions → MPFB` y carga el pack `makehuman_system_assets` (más ropa/ojos/cabello/piel/visemes según el proyecto).
2. **Material obligatorio para exportar: `GameEngine`**:
   - La piel multicapa procedural de Cycles **no** se traduce bien a Unity.
   - Configura `Apply assets → Library settings → Material: GameEngine` y **desmarca `Material Instances`** (o sobrescribe el modelo de material al cargar un preset) para obtener texturas PBR estándar exportables.
3. **Rig obligatorio para Unity Mecanim (`Humanoid`)**:
   - Usa **`GameEngine` rig** (mapeo **100% directo** en Unity Mecanim Humanoid).
   - O usa **`Mixamo` rig con extensiones Unity** (disponible en MPFB 2.0.11+) si vas a retargetear animaciones descargadas de Mixamo.
   - **Evita** exportar el rig `Default` o los huesos `ORG-*` de Rigify como `Humanoid` (rompe el mapeo de brazos/dedos).
4. **Crea SIEMPRE un `Export Copy` (no destruyas tu personaje editable)**:
   - Guarda el `.blend` maestro primero.
   - **Export Copy** duplica el personaje y automatiza: *bake* de shape keys, eliminación de *helper geometry*, aplicación o limpieza de *delete groups* (máscaras bajo la ropa) y preservación opcional de *targets* faciales (`Visemes 01/02`, `Faceunits 01`).
5. **Proxies para rendimiento / multitudes**: para NPCs secundarios o móvil, aplica un *Proxy* de menor resolución y elimina el `basemesh` solo en la copia de exportación.
6. **URP vs HDRP para realismo/hiperrealismo**:
   - **URP Lit**: ideal para PC indie, móvil y WebGL (buena piel con Smoothness ajustada y Normal Map).
   - **HDRP Lit (Subsurface Scattering + Diffusion Profile)**: ideal cuando el usuario pide explícitamente **hiperrealismo** en PC/consolas (piel translúcida en orejas/nariz, ojos con córnea especular, cabello con Alpha Clipping / Hair).

### Anti-patrones prohibidos

- Hacer `Bake shapekeys` y `Delete helpers` sobre el único `.blend` original (pierdes la capacidad de cambiar cuerpo o equipar ropa nueva).
- Exportar el material *Enhanced Skin* multicapa de Cycles esperando que se vea igual en Unity.
- Olvidar aplicar o eliminar los *Mask modifiers* (`delete groups`) del basemesh (en Unity aparece piel atravesando la ropa o huecos raros).
- Usar `Add Leaf Bones` al exportar el FBX del rig hacia Unity.

## Flujo de trabajo paso a paso

### Paso 1: Verificar instalación y assets de MPFB 2 en Blender

- Comprueba vía Blender MCP (`dir(bpy.ops.mpfb)`) o en la pestaña lateral `MPFB` si la extensión y `makehuman_system_assets` están cargados. Si faltan, indica al usuario cómo instalarlos desde *Get Extensions* + packs oficiales.

### Paso 2: Construir el personaje maestro (`.blend` editable)

1. Ajusta fenotipo (edad, género, proporciones, músculo, peso) y guarda `ArtSource/Blender/Hero_Master.blend`.
2. Configura material **`GameEngine`** (sin *Material Instances*) antes de añadir piel, ojos, dientes, cejas, pestañas, cabello y ropa.
3. Añade el rig **`GameEngine`** (o **`Mixamo` con extensiones Unity**).
4. Si necesitas expresiones o *lip-sync*, carga *targets* de `Visemes 01/02` y `Faceunits 01`.

### Paso 3: Generar `Export Copy` o preparar el basemesh

Sigue la guía detallada en [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md):
- Opción recomendada: botón **`Export Copy`** de MPFB 2 (conserva intacto el personaje maestro).
- Verifica que no quede geometría *helper* invisible, revisa *clipping* de ropa en poses extremas y exporta **Selected Objects** (jerarquía completa: Armature + mallas) en **FBX** con `Path Mode: Copy` (+ `Embed Textures` si prefieres un solo archivo) y **`Add Leaf Bones: OFF`**.

### Paso 4: Configurar en Unity 6 (`Humanoid` + Piel/Ojos/Pelo)

1. Coloca el FBX en `Assets/_Project/Art/Models/Characters/` y activa `Animation Type: Humanoid` → `Create From This Model` → `Apply` (revisa `Configure...` y verifica T-Pose verde).
2. Extrae texturas/materiales si usaste `Embed` o apunta a la carpeta `Textures/`.
3. Aplica la tabla de shaders de piel, ojos, córnea y cabello (URP Lit vs HDRP SSS) de [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md).
4. Conecta animaciones y LookAt/IK usando **`unity-animation-and-rigging`**.

## Checklist de verificación

- [ ] Existe un `.blend` maestro editable separado del *Export Copy* final.
- [ ] El modelo de material es `GameEngine` (sin nodos procedurales de Cycles).
- [ ] El rig es `GameEngine` o `Mixamo` con extensiones Unity (mapeo Humanoid 100% verde).
- [ ] Los *delete groups* / *helpers* fueron procesados sin piel atravesando la ropa.
- [ ] Se documentó si el proyecto usa URP Lit o HDRP SSS para piel/ojos/cabello.

## Referencias

- Guía completa MPFB 2 → FBX → Unity 6 (URP/HDRP), script `bpy` de inspección/exportación y tabla de materiales de piel/ojos/cabello en [references/mpfb2-unity-workflow.md](references/mpfb2-unity-workflow.md).
