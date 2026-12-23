---
name: unity-blender-modeling-prep
description: >-
  Modela kits modulares y limpia mallas 3D (de Tripo, Meshy o esculpido) en Blender usando Python bpy vía Blender MCP o CLI headless: escala métrica, pivote en la base, Apply All Transforms, Merge by Distance, Decimate, normales y generación automática de LOD0/LOD1/LOD2 + colisionador convexo. Úsala cuando el usuario pida modelar en Blender, limpiar un modelo IA, bajar polígonos, centrar pivote o crear LODs (Blender, bpy, retopology, decimate, LOD, collider, cleanup).
license: MIT
metadata:
  author: unity-agent-skills
  version: "2.0.0"
  category: "3d-pipeline"
  unity-version: "6000.x (LTS 2022.3 compatible)"
---

# Unity Blender Modeling & Prep

Convierte mallas crudas de **Tripo/Meshy** o *blockouts* rápidos en assets **limpios, ligeros y listos para Unity 6** mediante Python (`bpy`) y Blender MCP.

## Prompts simples que activan esta skill

- "Limpia este modelo de Meshy en Blender, centra el pivote abajo y bájalo a 5,000 triángulos."
- "Crea un kit modular de muros y suelos de 4x4 metros en Blender para un dungeon."
- "Genera automáticamente LOD0, LOD1, LOD2 y un collider convexo para este prop."
- "Clean up an imported Tripo GLB with bpy via Blender MCP and fix normals and scale."

## Reglas de oro (Blender → Unity 6)

1. **Guarda un respaldo `.blend` ANTES de ejecutar `bpy`**: `execute_blender_code` en Blender MCP ejecuta Python arbitrario sin historial seguro para todas las operaciones destructivas.
2. **Escala métrica real**: trabaja siempre con **`1 unidad Blender = 1 metro`** (puerta `2.2 m`, persona `1.75–1.8 m`, muro modular `2 m` o `4 m`).
3. **Pivote en la base (`Z = 0` en Blender)**: los props de suelo y personajes deben tener su origen en el centro horizontal (`X/Y`) y al mínimo de `Z` para apoyarse instantáneamente al arrastrarlos en Unity.
4. **Transforms limpios obligatorios**: aplica `Location` (cuando corresponda), `Rotation = (0, 0, 0)` y `Scale = (1, 1, 1)` (`bpy.ops.object.transform_apply`) antes de exportar o añadir LODs.
5. **Convención automática de LODs en Unity**: nombra las mallas hermanas como `<Asset>_LOD0`, `<Asset>_LOD1` y `<Asset>_LOD2` dentro del mismo padre o archivo FBX; Unity crea el componente **`LODGroup`** automáticamente al importar.
6. **Cero modificadores destructivos sin aplicar**: aplica `Mirror`, `Solidify`, `Bevel`, `Decimate` y triangula o verifica n-gons antes de exportar (manteniendo intacto el `.blend` maestro).

### Anti-patrones prohibidos

- Dejar mallas de Tripo/Meshy en 120,000 triángulos para un simple barril de escenario.
- Usar el objeto `LOD0` como `MeshCollider` en props complejos (crea un `<Asset>_Collider` convexo simple de < 200 tris).
- Correr `Decimate` fuerte sobre un personaje que tiene *Shape Keys* faciales o pesos de *rig* delicados sin probar deformaciones.
- Usar Blender MCP para intentar esculpir un dragón fotorrealista a base de primitivas: para orgánicos complejos usa `unity-ai-3d-assets` y para humanos `unity-mpfb2-characters`.

## Flujo de trabajo paso a paso

### Paso 1: Inspeccionar la escena y respaldar

1. Lista objetos, conteo de vértices/triángulos, dimensiones en metros y materiales presentes (`bpy.data.objects`).
2. Guarda `ArtSource/Blender/<asset>_backup.blend` antes de modificar la malla.

### Paso 2: Limpieza estándar de mallas IA (`cleanup_ai_mesh.py`)

Aplica el script en [references/blender-bpy-recipes.md](references/blender-bpy-recipes.md):
1. `Merge by Distance` (`0.0005 m`) para soldar vértices duplicados.
2. Recalcular normales consistentes hacia afuera (`normals_make_consistent`).
3. Escalar a la altura real en metros deseada y aplicar escala/rotación.
4. Mover el origen a la **base centrada** (`center X/Y`, `min Z`) y posicionar en `(0, 0, 0)`.
5. Reducir al presupuesto objetivo con `Decimate` (Collapse) manteniendo UVs intactas y revisar que la silueta siga limpia.

### Paso 3: Generar LODs y colisionador (`generate_lods_and_collider.py`)

- `LOD0`: `100%` (malla limpia base).
- `LOD1`: `~45%` de triángulos (media distancia).
- `LOD2`: `~18–20%` de triángulos (lejos).
- `Collider`: copia de baja densidad o *Convex Hull* simple (`_Collider`) sin material, lista para convertirse en `MeshCollider (Convex)` o primitiva en Unity.

### Paso 4: Modelado procedural / Kits modulares (opcional)

- Usa `create_modular_room_kit.py` (muros, esquinas, arco, suelo en grilla exacta de `4 m`) para construir blockouts en segundos y luego asignar materiales PBR de **Poly Haven**.

### Paso 5: Verificar en viewport y pasar al exportador

- Toma un screenshot desde Blender MCP (si está disponible) para confirmar proporciones, normales (sin caras negras invertidas) y apoyo exacto en el suelo.
- Continúa con **`unity-3d-import-pipeline`** para exportar a FBX/GLB e importarlo limpiamente en Unity 6.

## Checklist de verificación

- [ ] Existe copia `.blend` de respaldo antes de ejecutar operaciones destructivas.
- [ ] Dimensiones verificadas en metros (`1 BU = 1 m`) y `Scale = (1, 1, 1)`, `Rotation = (0, 0, 0)`.
- [ ] El origen/pivote está centrado en la base (`Z = 0`) para props de suelo.
- [ ] Triángulos dentro del presupuesto objetivo; normales orientadas hacia afuera.
- [ ] LODs siguen la convención `_LOD0`, `_LOD1`, `_LOD2` y el collider está simplificado.

## Referencias

- Scripts Python `bpy` listos para ejecutar (`cleanup_ai_mesh.py`, `generate_lods_and_collider.py` y `create_modular_room_kit.py`) en [references/blender-bpy-recipes.md](references/blender-bpy-recipes.md).
