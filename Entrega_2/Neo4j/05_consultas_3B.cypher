// 05_consultas_3B.cypher
// PARTE B.3.B - Consultas sobre areas medica y quirurgica.


// B1. Hospitales que ofrecen una especialidad medica y los que ofrecen una quirurgica,
// diferenciando ambos resultados (una fila por area).
MATCH (h:Hospital)-[r:OFRECE]->(:Especialidad)
WITH r.area_asistencial AS area, collect(DISTINCT h.nombre) AS hospitales
RETURN area, size(hospitales) AS num_hospitales, hospitales
ORDER BY area;


// B2. Especialidades que aparecen en dos o mas hospitales, y cuales son esos hospitales.
// Se cuentan hospitales distintos, no apariciones de la relacion.
// Esperado: E01-E06 en 6 hospitales, E07 y E09 en 5, E08 y E10 en 4.
MATCH (h:Hospital)-[:OFRECE]->(e:Especialidad)
WITH e, collect(DISTINCT h.nombre) AS hospitales
WHERE size(hospitales) >= 2
RETURN e.nombre AS especialidad, size(hospitales) AS num_hospitales, hospitales
ORDER BY num_hospitales DESC, especialidad;


// B3. Hospitales con al menos una especialidad medica y una quirurgica compartidas con otro hospital.
// "Compartida" = misma especialidad Y misma area asistencial en ambos hospitales.
// h1.id < h2.id evita que cada pareja salga dos veces. Esperado: 15 parejas.
MATCH (h1:Hospital)-[r1:OFRECE]->(e:Especialidad)<-[r2:OFRECE]-(h2:Hospital)
WHERE h1.id < h2.id
  AND r1.area_asistencial = r2.area_asistencial
WITH h1, h2,
     collect(DISTINCT r1.area_asistencial) AS areas,
     collect(DISTINCT e.nombre) AS compartidas
WHERE 'Médica' IN areas AND 'Quirúrgica' IN areas
RETURN h1.nombre AS hospital_1, h2.nombre AS hospital_2, compartidas
ORDER BY hospital_1, hospital_2;

// B3 (variante): solo la lista de hospitales que cumplen la condicion.
MATCH (h1:Hospital)-[r1:OFRECE]->(e:Especialidad)<-[r2:OFRECE]-(h2:Hospital)
WHERE h1.id < h2.id
  AND r1.area_asistencial = r2.area_asistencial
WITH h1, h2, collect(DISTINCT r1.area_asistencial) AS areas
WHERE 'Médica' IN areas AND 'Quirúrgica' IN areas
UNWIND [h1, h2] AS h
RETURN DISTINCT h.nombre AS hospital
ORDER BY hospital;


// B4. Comparar dos hospitales: especialidades comunes y las que aparecen solo en uno.
// Para otro par, cambiar los dos id (por ejemplo CH0049 y CH0041).
// La Paz (CH0041) vs Fuenlabrada (CH0086): 6 comunes (E01-E06) y 4 solo de La Paz (E07-E10).
MATCH (a:Hospital {id:'CH0041'}), (b:Hospital {id:'CH0086'})
MATCH (e:Especialidad)
OPTIONAL MATCH (a)-[ra:OFRECE]->(e)
OPTIONAL MATCH (b)-[rb:OFRECE]->(e)
WITH a, b, e, ra, rb
WHERE ra IS NOT NULL OR rb IS NOT NULL
RETURN e.nombre AS especialidad,
       ra.area_asistencial AS area_en_A,
       rb.area_asistencial AS area_en_B,
       CASE
         WHEN ra IS NOT NULL AND rb IS NOT NULL THEN 'Común'
         WHEN ra IS NOT NULL THEN 'Solo ' + a.nombre
         ELSE 'Solo ' + b.nombre
       END AS situacion
ORDER BY situacion, especialidad;
