// 01_restricciones.cypher
// PARTE B.1 - Restricciones de unicidad para evitar nodos duplicados.
// IF NOT EXISTS permite ejecutar el script varias veces sin error.

CREATE CONSTRAINT hospital_id_unique IF NOT EXISTS
FOR (h:Hospital) REQUIRE h.id IS UNIQUE;

CREATE CONSTRAINT centro_id_unique IF NOT EXISTS
FOR (c:CentroEspecialidades) REQUIRE c.id IS UNIQUE;

CREATE CONSTRAINT especialidad_id_unique IF NOT EXISTS
FOR (e:Especialidad) REQUIRE e.id IS UNIQUE;

CREATE CONSTRAINT municipio_nombre_unique IF NOT EXISTS
FOR (m:Municipio) REQUIRE m.nombre IS UNIQUE;

CREATE CONSTRAINT distrito_nombre_unique IF NOT EXISTS
FOR (d:Distrito) REQUIRE d.nombre IS UNIQUE;

// Comprobacion
SHOW CONSTRAINTS;
