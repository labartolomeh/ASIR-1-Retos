# GBD · SQL · Configurador de equipos

Un proveedor os pasa su catálogo de piezas: CPU, placas base, memorias, gráficas, fuentes y
almacenamiento, nuevas y reacondicionadas, de tres proveedores. Os lo damos ya pasado a un modelo,
con los datos cargados. Vuestro trabajo es **entender el modelo y hacerle preguntas**.

Ficheros (en Moodle, junto a este enunciado):

| Fichero | Qué es |
|---|---|
| `configurador.sql` | Crea la base `configurador` con las tablas de abajo y los datos. Se ejecuta entero con **Alt+X**, y después **F5** en la conexión |
| `catalogo-componentes.csv`, `compatibilidad-chipset.csv` | Lo que mandó el proveedor, tal cual. Solo para consultar de dónde sale cada dato |

Comprobación después de cargar: 3 proveedores, 11 familias, 9 chipsets, 18 compatibilidades y 58
componentes.

Precios, consumos y rendimiento son orientativos, y las compatibilidades están simplificadas. El
rendimiento es una puntuación inventada para comparar, no un *benchmark*.

Se trabaja por equipos. Las consultas, en `bd/configurador/consultas.sql` de vuestro repositorio,
con la pregunta y las filas que salen en un comentario encima de cada una.

## Qué hay que saber del hardware

- La **CPU** va en un hueco de la placa, el **socket** (AM4, AM5, LGA1700…). Pero que el hueco
  coincida no basta: quien decide qué CPU arranca es el **chipset** de la placa (B650, Z790, H610…)
  y su BIOS.
- Las CPU se agrupan en **familias** o generaciones (Ryzen 7000, Core 14.ª…). Un chipset admite
  unas familias y no otras. A veces la admite, pero solo después de **actualizar la BIOS** de la
  placa.
- Algunos chipsets permiten ***overclock***: subir la frecuencia de la CPU por encima de la de
  fábrica. Las CPU con «K» en el nombre (i5-13600K) están pensadas para eso.
- La **memoria** tiene que ser del tipo que admite la placa (DDR3, DDR4, DDR5).
- Los discos **NVMe** se pinchan en una ranura **M.2** de la placa. Los SATA van con cable y sirven
  en cualquiera.

## El modelo

```mermaid
erDiagram
    PROVEEDOR ||--o{ COMPONENTE : ofrece
    COMPONENTE ||--o| CPU : "es una"
    COMPONENTE ||--o| PLACA : "es una"
    COMPONENTE ||--o| RAM : "es una"
    COMPONENTE ||--o| GRAFICA : "es una"
    COMPONENTE ||--o| FUENTE : "es una"
    COMPONENTE ||--o| ALMACENAMIENTO : "es una"
    FAMILIA ||--o{ CPU : agrupa
    CHIPSET ||--o{ PLACA : lleva
    CHIPSET ||--o{ COMPATIBLE : admite
    FAMILIA ||--o{ COMPATIBLE : "es admitida"
```

Lo nuevo respecto a lo que habéis modelado hasta ahora:

| Entidad o relación | Por qué está |
|---|---|
| **COMPONENTE** y sus seis subtipos | Todas las piezas tienen marca, modelo, estado, precio, consumo y proveedor. Lo que solo tiene un tipo (el rendimiento de la CPU, la potencia de la fuente) va en su subtipo. Es una **jerarquía**: cada componente está en `componente` y, además, en la tabla de su tipo, con la misma `referencia` |
| **PROVEEDOR** | En el CSV, el nombre y el teléfono del proveedor se repetían en cada pieza |
| **FAMILIA** | El socket no es de cada CPU, es de su familia: todas las Ryzen 7000 son AM5. Si se guardara en cada CPU, se repetiría y se podría contradecir |
| **CHIPSET** | Lo mismo para las placas: el socket y si permite *overclock* dependen del chipset, no de cada placa |
| **COMPATIBLE** | Relación **N:M** entre CHIPSET y FAMILIA: un chipset admite varias familias y una familia va en varios chipsets. Tiene un atributo propio, `actualizar_bios`, que no es ni del chipset ni de la familia, sino de la pareja |

## Las tablas

Clave primaria en **negrita**; las claves ajenas dicen a qué tabla apuntan.

| Tabla | Columnas |
|---|---|
| `proveedor` | **`id_proveedor`**, `nombre`, `telefono` |
| `componente` | **`referencia`**, `tipo`, `marca`, `modelo`, `estado`, `precio_eur`, `consumo_w`, `id_proveedor` → `proveedor` |
| `familia` | **`nombre`**, `socket` |
| `chipset` | **`nombre`**, `fabricante`, `socket`, `permite_oc` |
| `compatible` | **`chipset`** → `chipset`, **`familia`** → `familia`, `actualizar_bios` |
| `cpu` | **`referencia`** → `componente`, `familia` → `familia`, `rendimiento` |
| `placa` | **`referencia`** → `componente`, `chipset` → `chipset`, `tipo_ram`, `formato`, `ranuras_m2` |
| `ram` | **`referencia`** → `componente`, `tipo_ram`, `capacidad_gb` |
| `grafica` | **`referencia`** → `componente`, `vram_gb`, `rendimiento` |
| `fuente` | **`referencia`** → `componente`, `potencia_w` |
| `almacenamiento` | **`referencia`** → `componente`, `interfaz` (`SATA` o `NVMe`), `capacidad_gb` |

`permite_oc` y `actualizar_bios` son `BOOLEAN`: en MariaDB se guardan como 1 (verdadero) y 0
(falso). Por eso `SUM(permite_oc)` cuenta los chipsets que lo permiten.

Antes de empezar, abrid cada tabla en DBeaver y mirad sus datos. Buscad la Ryzen 5 7600 en
`componente`, después en `cpu`, y su familia en `familia`: así se recorre el modelo.

## Reglas de compatibilidad

| Regla | Dónde se mira |
|---|---|
| La CPU va en una placa si `compatible` tiene la pareja (chipset de la placa, familia de la CPU). Si `actualizar_bios` es verdadero, se puede, pero hay que actualizar la BIOS antes | `cpu.familia`, `placa.chipset`, `compatible` |
| La memoria va en una placa del mismo tipo | `ram.tipo_ram`, `placa.tipo_ram` |
| Un disco NVMe necesita una placa con al menos una ranura M.2 | `almacenamiento.interfaz`, `placa.ranuras_m2` |
| La fuente da al menos 1,5 veces el consumo de todo lo demás | `fuente.potencia_w`, `componente.consumo_w` |
| La potencia de un equipo es el rendimiento de la CPU más el de la gráfica | `cpu.rendimiento`, `grafica.rendimiento` |

## Parte 1 · Consultas de una tabla

Sin `JOIN`: cada pregunta se contesta con una tabla. Cuando haga falta un dato de otra, se hace una
segunda consulta y se mira a mano, como con el máximo goleador de la liga.

| # | Pregunta |
|---|---|
| C1 | ¿Cuántas piezas hay de cada tipo? De más a menos |
| C2 | Por tipo y estado (nuevo o reacondicionado): cuántas piezas hay y su precio medio, con dos decimales |
| C3 | Por proveedor: cuántas piezas, valor total, pieza más barata y más cara. ¿Cómo se llama cada proveedor? |
| C4 | Familias de CPU con un rendimiento medio de más de 150, de más a menos |
| C5 | Sockets que comparten dos familias o más. ¿Qué quiere decir para el montaje? |
| C6 | Por fabricante, cuántos chipsets hay y cuántos permiten *overclock* |
| C7 | Chipsets que admiten tres familias o más, y cuántas de ellas piden actualizar la BIOS |
| C8 | Placas DDR5 con dos ranuras M.2 o más, de más ranuras a menos |
| C9 | Memorias por tipo: cuántos kits, cuántos GB suman y el kit más grande |
| C10 | Almacenamiento por interfaz: cuántas unidades y cuántos GB en total |
| C11 | ¿Qué familias no admite ningún chipset? Compara `familia` con `compatible`. ¿Qué pasa con esas CPU? |
| C12 | El Core i5-8400, paso a paso: su referencia, su familia, su socket, las placas con ese socket y si su chipset admite la familia. ¿Se puede montar? |

## Parte 2 · Las preguntas del configurador

Cuando esté visto el `JOIN`.

| # | Pregunta |
|---|---|
| P1 | ¿Qué placas base sirven para el Ryzen 5 7600? |
| P2 | ¿Qué memorias se pueden montar en la ASUS PRIME Z790-P? |
| P3 | ¿Cuánto consume esta configuración y qué potencia mínima de fuente necesita? Ryzen 5 7600, Gigabyte B650M DS3H, Kingston FURY Beast 2x16 GB DDR5, RTX 4070 SUPER, Samsung 980 1 TB |
| P4 | La fuente más barata que vale para la configuración de P3 |
| P5 | Rendimiento por euro de cada CPU, de mejor a peor. ¿Qué pasa con las reacondicionadas? |
| P6 | Cuántas referencias y qué valor de catálogo tiene cada proveedor, con su nombre |
| P7 | El equipo más potente que se puede montar por menos de 1200 €, con todo compatible y una pieza de cada tipo. ¿Lo montaríais? Si no, ¿qué regla falta? |
| P8 | Un equipo del aula tiene una placa con chipset H81 y memoria DDR3. ¿Qué CPU y qué memorias del catálogo le sirven? |
| P9 | Las CPU que no se pueden montar en ninguna placa del catálogo |
| P10 | Las parejas CPU–placa que solo funcionan actualizando la BIOS |
| P11 | Las placas en las que no se puede montar un disco NVMe |
