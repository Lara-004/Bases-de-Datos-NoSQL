// 04_consultas_3A.cypher
// PARTE B.3.A - Consultas estructurales y territoriales.


// A1. Centros de especialidades vinculados a cada hospital, con su municipio.
// OPTIONAL MATCH mantiene los hospitales sin centros (Gregorio Maranon sale con centro null).
MATCH (h:Hospital)
OPTIONAL MATCH (h)<-[:VINCULADO_A]-(c:CentroEspecialidades)-[:UBICADO_EN]->(m:Municipio)
RETURN h.nombre AS hospital, c.nombre AS centro, m.nombre AS municipio
ORDER BY hospital, centro;


// A2. Hospitales y centros de especialidades de un municipio seleccionado.
// Cambiar 'Madrid' por 'Getafe', 'Fuenlabrada' o 'Colmenar Viejo' para probar otros.
WITH 'Madrid' AS municipio
MATCH (x)-[:UBICADO_EN]->(:Municipio {nombre: municipio})
WHERE x:Hospital OR x:CentroEspecialidades
OPTIONAL MATCH (x)-[:EN_DISTRITO]->(d:Distrito)
RETURN CASE WHEN x:Hospital THEN 'Hospital' ELSE 'Centro de especialidades' END AS tipo,
       x.id AS id, x.nombre AS nombre, d.nombre AS distrito
ORDER BY tipo, nombre;


// A3. Hospitales con centros de especialidades en mas de un distrito de Madrid.
// Esperado: La Paz (Tetuan, Fuencarral-El Pardo) y Clinico San Carlos (Chamberi, Latina).
MATCH (h:Hospital)<-[:VINCULADO_A]-(c:CentroEspecialidades)-[:EN_DISTRITO]->(d:Distrito)
WITH h, collect(DISTINCT d.nombre) AS distritos
WHERE size(distritos) > 1
RETURN h.nombre AS hospital, distritos, size(distritos) AS num_distritos;
