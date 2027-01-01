# EcoTrophia

Juego de evolución y supervivencia de microorganismos en un ecosistema vivo. Partes pequeño y defines tu nicho según cómo te alimentas, te defiendes y te relacionas.
Inspiración: la primera fase de Spore y Evolde.

**Principio central:** sirve tanto para sobrevivir y evolucionar como para crear y experimentar. La complejidad es configurable.

## Estado actual
- Criatura formada por células (boca, músculo, púa, grasa).
- Movimiento, giro, aceleración y desaceleración.
- Nutrientes repartidos por el mapa, que se pueden comer.
- Mapa de 10×10 tiles de 100×100 m, vista desde arriba, movimiento en un plano.

## Próximo prototipo
- [ ] Editor de criaturas (máximo 100 células, al menos una célula, todo conectado)
- [ ] No permitir aparecer si velocidad, giro, aceleración o desaceleración no son mayores que 0
- [ ] Comer suma energía; gastarla; morir sin energía
- [ ] Interfaz de vida y energía
- [ ] Otros organismos que compitan
- [ ] Temperatura como primera variable ambiental

## Variables
- **Ambientales (4):** temperatura, presión (se ajusta de a poco; los cambios bruscos dañan), radiación (daño acumulativo) y pH (equilibrio interno).
- **Internas (10):** vida, energía, consumo, velocidad, giro, aceleración, desaceleración, regeneración, visión y fuerza.
- **Inducidas (2):** toxicidad y deuda metabólica (forzar el cuerpo ahora y rendir menos después).
- **Previas (antes de aparecer):** ADN (costo de cada célula) y tamaño (células usadas, máximo 100).

El aturdimiento es un estado temporal, no una variable. El tamaño es distinto de la fuerza.

## Cuerpo y combate
- Estructuras posibles: mandíbulas, mazos, pinzas, espinas y tentáculos. Definen cómo se aplica la fuerza.
- Algunas armas tienen riesgo para quien las usa (calor, corrosión).
- Habilidades: señales químicas para alertar, agrupar, inhibir, confundir o coordinar (como el quorum sensing).

## Ecosistema
- Caminos: depredador apex, sigiloso, herbívoro defensivo, colonias, simbiosis.
- Biomas: volcánico, tropical, oceánico, pantanoso, floral, abisal, desértico, glacial, cristalino, coralino, radiactivo.
- Corrientes que transportan nutrientes, oxígeno, organismos y sustancias.
- Eventos: sequías, olas de calor o frío, erupciones, terremotos, floraciones, acidificación, derrames, falta de oxígeno.

## Modos y configuración
- Juego base oficial (equilibrado, con logros) y expansión con más complejidad.
- Estilos: supervivencia, juguetería, ecosistema creativo y experimentación.
- Reglas ajustables: hambre, mortalidad, daño, recursos, reproducción y evolución.
- Logros oficiales separados de los de mundos personalizados.

## Técnica
- Godot 4 y GDScript; multijugador en el futuro.
- Modelos posibles en Blender (`.glb`), con colisiones simples.
- Separar datos biológicos de su representación visual.

## Por decidir
- Forma de las células: cubo, octágono o círculo.
- Estructuras como células especiales o piezas móviles.
- Cómo se gana ADN, cómo funciona el daño y qué se pierde al morir.
- Lista final de biomas y contenido de la expansión.
- Licencia y comercialización. Lo ya publicado con licencia abierta no se puede revocar.

## Ideas sueltas
Nada de esto se implementa hasta pasarlo a una sección de arriba.

- AAAA-MM-DD:

## Descartadas
- Hacerlo en Roblox.
- Infección como variable.
