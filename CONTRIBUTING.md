# Contribuir a `unity-agent-skills`

Gracias por mejorar este repositorio. Todas las habilidades siguen el estándar abierto [`agentskills.io`](https://agentskills.io/specification).

## Cómo crear una nueva skill en 4 pasos

1. **Crea la carpeta en `kebab-case`** dentro de `skills/`:
   ```text
   skills/unity-mi-habilidad/
   ├── SKILL.md
   └── references/
       └── mi-plantilla.md
   ```
2. **Escribe el `SKILL.md`** con:
   - Frontmatter YAML válido (`name` idéntico a la carpeta, `description` clara de 1–1024 caracteres con keywords en español e inglés, `license: MIT` y `metadata` con solo valores `string`).
   - Secciones recomendadas: *Prompts simples*, *Reglas de oro (Unity 6 + LTS)*, *Flujo de trabajo paso a paso*, *Checklist de verificación* y *Referencias*.
   - Máximo **500 líneas** (idealmente 110–200 líneas); mueve código C#, HLSL o UXML extenso a `references/`.
   - Enlaza **todos** los archivos de `references/` desde `SKILL.md` usando rutas relativas de un solo nivel (`references/mi-plantilla.md`).
3. **Registra la skill en la documentación**:
   - Añade su entrada en `CATALOG.json`.
   - Añade una fila en `README.md` y en los adaptadores de `adapters/` (para que los agentes la enruten automáticamente).
4. **Valida localmente antes de hacer commit**:
   ```bash
   python3 scripts/validate_skills.py
   bash -n scripts/install.sh
   python3 -m py_compile scripts/validate_skills.py scripts/export_prompt_pack.py
   ```

## Estándar técnico de código Unity

- Usa **Unity 6 (`6000.x`)** como objetivo principal e indica brevemente cualquier diferencia con **Unity 2022.3 LTS** (`linearVelocity` vs `velocity`, Cinemachine 3 vs 2, `Awaitable` vs corrutinas).
- No incluyas APIs obsoletas (`FindObjectOfType`, `UI.Text`, `BinaryFormatter`, `AudioSource.PlayClipAtPoint` en bucles).
- Todo ejemplo C# debe declarar `namespace`, `[SerializeField] private` y evitar allocaciones en `Update`/`FixedUpdate`.
