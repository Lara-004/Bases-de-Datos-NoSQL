// ---------- B.3.C ----------

// ---------- C1. Cadena entre 2 hospitales por especialidades compartidas
MATCH path = (h1:Hospital {id: 'CH0049'})-[r1:OFRECE]->(e:Especialidad)<-[r2:OFRECE]-(h2:Hospital {id: 'CH0086'})
WHERE r1.area_asistencial = r2.area_asistencial
RETURN
  h1.nombre AS hospital_origen,
  e.nombre AS especialidad_puente,
  r1.area_asistencial AS area_comun,
  h2.nombre AS hospital_destino,
  [n IN nodes(path) | n.nombre] AS cadena_nodos
ORDER BY especialidad_puente;

// ---------- C.2 Camino de longitud mínima entre dos centros
MATCH (c1:CentroEspecialidades {id: 'C02'}),
      (c2:CentroEspecialidades {id: 'C06'})
MATCH p = shortestPath((c1)-[:VINCULADO_A|UBICADO_EN|EN_DISTRITO|DISTRITO_DE|OFRECE*]-(c2))
RETURN
  length(p) AS longitud_camino,
  [n IN nodes(p) | labels(n)[0] + ': ' + n.nombre] AS nodos_recorrido,
  [r IN relationships(p) | type(r)] AS relaciones_recorrido;

// ---------- C.3 Caso en el que no existe camino válido

MATCH (c1:CentroEspecialidades {id: 'C02'}),
      (c2:CentroEspecialidades {nombre: 'Los Ángeles'})
OPTIONAL MATCH p = shortestPath((c1)-[:VINCULADO_A|EN_DISTRITO*]-(c2))
RETURN
  c1.nombre AS centro_origen,
  c2.nombre AS centro_destino,
  CASE WHEN p IS NULL THEN 'No existe camino válido con las relaciones permitidas' ELSE 'Camino encontrado' END AS resultado,
  length(p) AS longitud;