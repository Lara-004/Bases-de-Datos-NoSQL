// 02_carga.cypher
// PARTE B.2 - Carga de nodos y relaciones con UNWIND y MERGE.
// Datos tomados de los CSV/JSON del catalogo (mismos identificadores que en MongoDB).
// Script repetible: MERGE evita duplicados al ejecutarlo varias veces.
// Ejecutar los bloques en orden.


// ---------- 2.1 Especialidades ----------
UNWIND [
  {id:'E01', nombre:'Dermatología'},
  {id:'E02', nombre:'Psiquiatría'},
  {id:'E03', nombre:'Pediatría'},
  {id:'E04', nombre:'Alergología'},
  {id:'E05', nombre:'Neurología'},
  {id:'E06', nombre:'Oftalmología'},
  {id:'E07', nombre:'Neurocirugía'},
  {id:'E08', nombre:'Cirugía pediátrica'},
  {id:'E09', nombre:'Angiología y Cirugía Vascular'},
  {id:'E10', nombre:'Cirugía maxilofacial'}
] AS esp
MERGE (e:Especialidad {id: esp.id})
SET e.nombre = esp.nombre;


// ---------- 2.2 Municipios ----------
UNWIND ['Madrid','Colmenar Viejo','Getafe','Fuenlabrada'] AS n
MERGE (:Municipio {nombre: n});


// ---------- 2.3 Distritos (todos del municipio de Madrid) ----------
MATCH (m:Municipio {nombre:'Madrid'})
UNWIND ['Chamberí','Fuencarral-El Pardo','Hortaleza','Latina',
        'Moncloa-Aravaca','Retiro','Tetuán'] AS n
MERGE (d:Distrito {nombre: n})
MERGE (d)-[:DISTRITO_DE]->(m);


// ---------- 2.4 Hospitales, municipio y distrito ----------
UNWIND [
  {id:'CH0041', nombre:'Hospital Universitario La Paz', municipio:'Madrid', distrito:'Fuencarral-El Pardo', direccion:'PASEO de la Castellana 261', codigo_postal:'28046'},
  {id:'CH0049', nombre:'Hospital Universitario Ramón y Cajal', municipio:'Madrid', distrito:'Fuencarral-El Pardo', direccion:'CTRA de Colmenar Viejo KM.9,1', codigo_postal:'28034'},
  {id:'CH0053', nombre:'Hospital Clínico San Carlos', municipio:'Madrid', distrito:'Moncloa-Aravaca', direccion:'CALLE del Profesor Martín Lagos s/n', codigo_postal:'28040'},
  {id:'CH0075', nombre:'Hospital Universitario de Getafe', municipio:'Getafe', distrito:'', direccion:'CTRA de Madrid-Toledo KM.12,500', codigo_postal:'28905'},
  {id:'CH0086', nombre:'Hospital Universitario de Fuenlabrada', municipio:'Fuenlabrada', distrito:'', direccion:'CMNO del Molino 2', codigo_postal:'28942'},
  {id:'CH0034', nombre:'Hospital General Universitario Gregorio Marañón', municipio:'Madrid', distrito:'Retiro', direccion:'CALLE del Doctor Esquerdo 46', codigo_postal:'28007'}
] AS h
MERGE (n:Hospital {id: h.id})
SET n.nombre = h.nombre, n.direccion = h.direccion, n.codigo_postal = h.codigo_postal
WITH n, h
MATCH (m:Municipio {nombre: h.municipio})
MERGE (n)-[:UBICADO_EN]->(m)
WITH n, h
WHERE h.distrito <> ''
MATCH (d:Distrito {nombre: h.distrito})
MERGE (n)-[:EN_DISTRITO]->(d);


// ---------- 2.5 Centros de especialidades: ubicacion, distrito y vinculacion ----------
UNWIND [
  {id:'C01', nombre:'José Marvá', municipio:'Madrid', distrito:'Tetuán', direccion:'Calle Bravo Murillo, 317', hospital:'CH0041'},
  {id:'C02', nombre:'Peñagrande', municipio:'Madrid', distrito:'Fuencarral-El Pardo', direccion:'Calle Isla de Cerdeña, s/n', hospital:'CH0041'},
  {id:'C03', nombre:'Colmenar Viejo Sur', municipio:'Colmenar Viejo', distrito:'', direccion:'Calle Doctor Cecilio de la Morena Arranz, 2', hospital:'CH0041'},
  {id:'C04', nombre:'Emigrantes', municipio:'Madrid', distrito:'Hortaleza', direccion:'Calle Arequipa, 30', hospital:'CH0049'},
  {id:'C05', nombre:'Modesto Lafuente', municipio:'Madrid', distrito:'Chamberí', direccion:'Calle Modesto Lafuente, 21', hospital:'CH0053'},
  {id:'C06', nombre:'Avenida de Portugal', municipio:'Madrid', distrito:'Latina', direccion:'Avenida de Portugal, 155', hospital:'CH0053'},
  {id:'C07', nombre:'Los Ángeles', municipio:'Getafe', distrito:'', direccion:'Avenida de los Ángeles, 53', hospital:'CH0075'},
  {id:'C08', nombre:'El Arroyo', municipio:'Fuenlabrada', distrito:'', direccion:'Calle Comunidad de Madrid, 10', hospital:'CH0086'}
] AS c
MERGE (n:CentroEspecialidades {id: c.id})
SET n.nombre = c.nombre, n.direccion = c.direccion
WITH n, c
MATCH (m:Municipio {nombre: c.municipio})
MATCH (h:Hospital {id: c.hospital})
MERGE (n)-[:UBICADO_EN]->(m)
MERGE (n)-[:VINCULADO_A]->(h)
WITH n, c
WHERE c.distrito <> ''
MATCH (d:Distrito {nombre: c.distrito})
MERGE (n)-[:EN_DISTRITO]->(d);


// ---------- 2.6 Oferta asistencial de los hospitales ----------
UNWIND [
  {id:'CH0041', medica:['E02','E03','E04','E05'],       quirurgica:['E01','E06','E07','E08','E09','E10']},
  {id:'CH0049', medica:['E01','E02','E03','E04','E05'], quirurgica:['E06','E07','E08','E09','E10']},
  {id:'CH0053', medica:['E02','E03','E04','E05'],       quirurgica:['E01','E06','E07','E08','E09','E10']},
  {id:'CH0075', medica:['E02','E03','E04','E05'],       quirurgica:['E01','E06','E07','E09']},
  {id:'CH0086', medica:['E02','E03','E04','E05'],       quirurgica:['E01','E06']},
  {id:'CH0034', medica:['E02','E03','E04','E05'],       quirurgica:['E01','E06','E07','E08','E09','E10']}
] AS o
MATCH (x:Hospital {id: o.id})
UNWIND [e IN o.medica | {esp:e, area:'Médica'}] + [e IN o.quirurgica | {esp:e, area:'Quirúrgica'}] AS par
MATCH (esp:Especialidad {id: par.esp})
MERGE (x)-[r:OFRECE]->(esp)
SET r.area_asistencial = par.area;


// ---------- 2.7 Oferta asistencial de los centros de especialidades ----------
UNWIND [
  {id:'C01', medica:['E04','E05'],       quirurgica:['E01','E06']},
  {id:'C02', medica:['E05'],             quirurgica:['E01','E06']},
  {id:'C03', medica:['E05'],             quirurgica:['E01','E06']},
  {id:'C04', medica:['E01','E05'],       quirurgica:['E06']},
  {id:'C05', medica:['E02','E05'],       quirurgica:['E01','E06']},
  {id:'C06', medica:['E03','E05'],       quirurgica:['E01','E06']},
  {id:'C07', medica:['E05'],             quirurgica:['E01','E06']},
  {id:'C08', medica:['E02','E03','E04'], quirurgica:['E06']}
] AS o
MATCH (x:CentroEspecialidades {id: o.id})
UNWIND [e IN o.medica | {esp:e, area:'Médica'}] + [e IN o.quirurgica | {esp:e, area:'Quirúrgica'}] AS par
MATCH (esp:Especialidad {id: par.esp})
MERGE (x)-[r:OFRECE]->(esp)
SET r.area_asistencial = par.area;
