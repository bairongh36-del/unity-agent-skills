# PROMPTS.md — Recetario de Prompts Simples para Unity

No necesitas escribir párrafos largos. Con las skills instaladas, una sola frase clara activa la arquitectura, los patrones de Unity 6 y las validaciones correctas.

## La fórmula de 1 línea

```text
[Acción] + [Género o sistema] + [2 detalles clave]
```

**Ejemplos:**
- *"Crea un **platformer 2D** con **coyote time** y **5 monedas hasta la meta**."*
- *"Añade **enemigos con FSM** que **patrullen por 3 puntos** y **telegrafíen el golpe**."*
- *"Optimiza **este controlador** para **cero GC en Update** y **60 FPS en móvil**."*

---

## Receta 1: Platformer 2D completo en 5 prompts

1. **Plan y base**
   > *"Crea un platformer 2D en Unity 6 estilo Celeste con salto responsivo, coyote time, doble salto y meta de nivel."*
2. **Escena automática en un clic**
   > *"Genera un menú `Tools/GameSetup/Build Vertical Slice` que cree los prefabs, plataformas, pinchos, cámara Cinemachine con límites y registre la escena."*
3. **UI y pausa**
   > *"Añade un HUD en UI Toolkit con vidas, contador de gemas y menú de pausa con navegación por teclado y mando."*
4. **Game feel y audio**
   > *"Agrega `SoundCueSO` con pool de `AudioSource`, squash & stretch al saltar/aterrizar y hit-flash + hitstop breve al recibir daño."*
5. **Calidad y exportación**
   > *"Agrega tests EditMode para las reglas de checkpoint/puntuación y un `BuildAutomation.cs` para exportar Windows 64 y WebGL."*

---

## Receta 2: Action Roguelike Top-Down 2D en 5 prompts

1. **Core loop**
   > *"Planifica un roguelike top-down 2D de acción en Unity 6: moverse, disparar con pool, oleadas de enemigos y game over con reinicio rápido."*
2. **Movimiento y combate**
   > *"Implementa el movimiento top-down fluido con dash e invulnerabilidad, `HealthComponent` y proyectiles usando `ObjectPool<T>`."*
3. **Enemigos y oleadas**
   > *"Crea una FSM modular para enemigos (perseguir y atacar) y un `WaveSpawner` configurable con ScriptableObjects."*
4. **UI y progresión**
   > *"Haz un HUD con barras de vida/XP y un panel de subir de nivel con 3 mejoras elegibles usando ScriptableObjects."*
5. **Polish y rendimiento**
   > *"Optimiza los spawns y colisiones para que sean Zero-GC (`NonAlloc`) y añade screen shake + shader URP de dissolve al morir."*

---

## Receta 3: Acción 3D en Tercera Persona (TPS) en 5 prompts

1. **Vertical Slice 3D**
   > *"Crea el MVP de un juego de acción 3D en tercera persona en Unity 6 URP con combate cuerpo a cuerpo y una arena con 2 enemigos."*
2. **Cámara y control**
   > *"Configura `InputReaderSO` con teclado/mando, cámara orbital Cinemachine 3 y `ThirdPersonController` relativo a la cámara."*
3. **Combate y NavMesh**
   > *"Implementa `MeleeHitbox3D` con `OverlapSphereNonAlloc`, `IDamageable`, y enemigos con `NavMeshAgent` y cono de visión con Gizmos."*
4. **Escena bakeada y polish**
   > *"Crea un Editor builder que arme la arena 3D, añada luz direccional y prefabs; agrega hitstop y hit-flash al conectar un golpe."*
5. **Guardado y release**
   > *"Añade guardado JSON atómico de la mejor puntuación/progreso, `.gitignore` + Git LFS y workflow de GitHub Actions."*

---

## Prompts rápidos por tarea

| Necesidad | Prompt listo para copiar |
| --- | --- |
| **Ordenar un proyecto existente** | `"Audita mi carpeta Assets y propón la estructura Assets/_Project con .asmdef sin romper referencias."` |
| **Crear escena sin editar YAML** | `"Crea un script de Editor idempotente bajo Tools/GameSetup que arme la escena y los prefabs."` |
| **Input dual teclado + mando** | `"Crea InputReaderSO con mapas Gameplay y UI para el New Input System."` |
| **Mejorar un salto "flotante"** | `"Revisa mi controlador 2D y añade coyote time, jump buffer, corte de salto y gravedad extra al caer."` |
| **Desacoplar UI** | `"Reemplaza el polling en Update por ScriptableObject Event Channels conectados al HUD."` |
| **Volumen con AudioMixer** | `"Crea un helper para conectar sliders de Master/Music/SFX al AudioMixer en decibelios reales."` |
| **Guardar sin corromper datos** | `"Implementa AtomicJsonSaveService (.tmp + .bak + schemaVersion) en persistentDataPath."` |
| **Debuggear un bug raro** | `"Revisa por qué OnTriggerEnter2D no dispara y dime qué capas/Rigidbody verificar antes de cambiar código."` |
| **Quitar tirones de FPS** | `"Revisa estos scripts buscando GC Alloc en Update, LINQ o GetComponent repetido y reescríbelos."` |
| **Compilar desde CI/CD** | `"Añade BuildAutomation.cs para Android AAB y PC, más un workflow game-ci en GitHub Actions."` |

---

## Consejo para agentes web (ChatGPT / Claude.ai / Gemini Web)

1. Genera tu pack (con `npx` o con Python):
   ```bash
   npx git+https://github.com/bairongh36-del/unity-agent-skills.git export --all --include-references --output prompt-pack.md
   # o localmente con Python:
   python3 scripts/export_prompt_pack.py --all --include-references --output prompt-pack.md
   ```
2. Súbelo al chat o a *Project Knowledge*.
3. Luego usa exactamente los mismos prompts simples de arriba.
