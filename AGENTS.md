# AGENTS.md

## Proyecto
EcoTrophia: juego de evolución en un ecosistema, hecho en Godot 4.8 (GDScript, renderer GL Compatibility). El proyecto de Godot está en `ecotrophia/`.
La criatura se forma con células; la vista es desde arriba y el movimiento ocurre en el plano XZ.

## Antes de actuar
- Si hay cualquier duda sobre el objetivo, el diseño o el alcance, pregunta antes de hacer nada.
- Haz solo lo pedido. Propón las mejoras aparte, sin implementarlas.
- Explica el porqué de las decisiones importantes.
- No hagas commit, push ni borres archivos sin permiso.
- No agregues addons ni dependencias sin consultarlo.

## Idioma
- Código en inglés: variables, funciones, clases, constantes, señales, nodos, archivos y carpetas.
- Comentarios en español.
- Textos visibles del juego en español.

## Convenciones de Godot
- Archivos, carpetas, funciones, variables y señales en `snake_case`.
- Clases y nodos en `PascalCase`; constantes y valores de enum en `CONSTANT_CASE`.
- Señales nombradas en pasado (`food_eaten`).
- Tipado estático siempre.
- Indentación con tabs.
- Escenas en `scenes/`, scripts en `scripts/`, partes del cuerpo en `parts/`.
- Comunicación: llamadas hacia abajo en el árbol, señales hacia arriba.
- Stats y valores de balance como `@export`, sin números mágicos.

## Estilo
- Sin líneas en blanco dentro de una función; solo entre bloques.
- Comentarios breves y solo cuando aporten el porqué.
- No separar en más archivos o funciones de lo necesario.

## Recursos gráficos
- Los vectores van en archivos `.svg`, no dibujados por código ni incrustados como texto.

## Multijugador (futuro)
No implementar red hasta que se pida, pero no cerrar la puerta:
- Separar la entrada (controladores) de la simulación (`Creature`).
- No asumir que hay un solo jugador (sin referencias globales a "el jugador").
- Las reglas (daño, energía, comer, evolución) deben poder ejecutarse solo en un servidor autoritativo.
- El azar del mundo usa `RandomNumberGenerator` con semilla.

## Seguridad
- Sin credenciales, tokens ni rutas personales en el repositorio.
- Validar todo dato externo (partidas guardadas, archivos, red).
- No cargar recursos (`.tres`, `.res`, `.tscn`) de fuentes no confiables: pueden ejecutar código.
- Manejar los errores de archivos y red; no ignorar los `Error` que retornan.

## Optimización
- Pensar en muchas criaturas de hasta 100 células cada una.
- Compartir materiales y mallas en vez de crear uno por instancia.
- Evitar trabajo repetido en `_process` y `_physics_process`; preferir señales.
- Medir con el profiler antes de optimizar algo complejo.

## Git y verificación
- No versionar `.godot/`; sí los archivos `.uid` e `.import`.
- Mover o renombrar recursos desde el editor de Godot, para no romper referencias.
- Commits pequeños con formato `tipo: descripción` (`feat`, `fix`, `refactor`, `docs`, `chore`).
- Antes de dar algo por terminado, probarlo en Godot. Si no se pudo, decirlo.
