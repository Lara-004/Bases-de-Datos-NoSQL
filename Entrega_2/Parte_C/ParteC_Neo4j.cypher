// Parte C - Neo4j
// Buscamos Dermatología (E01) en área Quirúrgica en el distrito Fuencarral-El Pardo
WITH ['CH0041'] AS ids_encontrados, 'E01' AS id_esp, 'Quirúrgica' AS area

MATCH (n)-[r:OFRECE {area_asistencial: area}]->(e:Especialidad {id: id_esp})
WHERE n.id IN ids_encontrados
OPTIONAL MATCH (n)-[:VINCULADO_A]->(h_ref:Hospital)
OPTIONAL MATCH (n)-[:UBICADO_EN]->(m:Municipio)
OPTIONAL MATCH (n)-[:EN_DISTRITO]->(d:Distrito)

OPTIONAL MATCH (alt)-[r_alt:OFRECE {area_asistencial: area}]->(e)
WHERE NOT alt.id IN ids_encontrados

RETURN
  n.id AS id,
  n.nombre AS denominacion,
  labels(n)[0] AS tipo,
  m.nombre AS municipio,
  d.nombre AS distrito,
  e.nombre AS especialidad_comprobada,
  r.area_asistencial AS area,
  h_ref.nombre AS hospital_vinculacion,
  collect(DISTINCT alt.nombre) AS otros_centros_coincidentes;
