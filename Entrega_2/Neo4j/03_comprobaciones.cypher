// 03_comprobaciones.cypher
// PARTE B.2 - Comprobacion de recuentos de nodos y relaciones.
//
// Resultados esperados:
//   Nodos:       Hospital 6, CentroEspecialidades 8, Especialidad 10, Municipio 4, Distrito 7  (total 35)
//   Relaciones:  UBICADO_EN 14, EN_DISTRITO 9, DISTRITO_DE 7, VINCULADO_A 8, OFRECE 82       (total 120)
//   OFRECE:      54 de hospitales + 28 de centros
// Para demostrar que no hay duplicados: ejecutar 02_carga.cypher otra vez y repetir este script.

// Nodos por etiqueta
MATCH (n)
RETURN labels(n)[0] AS etiqueta, count(*) AS total
ORDER BY etiqueta;

// Relaciones por tipo
MATCH ()-[r]->()
RETURN type(r) AS relacion, count(*) AS total
ORDER BY relacion;

// OFRECE por tipo de entidad
MATCH (x)-[:OFRECE]->()
RETURN labels(x)[0] AS tipo, count(*) AS total;

// Totales
MATCH (n)
WITH count(n) AS total_nodos
MATCH ()-[r]->()
RETURN total_nodos, count(r) AS total_relaciones;
