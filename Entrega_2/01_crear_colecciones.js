db = db.getSiblingDB("sanidad_madrid");

// Creacion de colecciones

db.createCollection("hospitales");
db.createCollection("centros");
db.createCollection("especialidades");

// Comprobacion

printjson(db.getCollectionNames());