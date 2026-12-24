
db = db.getSiblingDB("sanidad_madrid");

// Eliminar los indices anteriores (se mantiene el de _id)

db.hospitales.dropIndexes();
db.centros.dropIndexes();


// Hospitales de Madrid sin indice

let hospitalesAntes = db.hospitales.find(
    { municipio: "Madrid" }
).sort({ nombre: 1 }).explain("executionStats");

printjson(hospitalesAntes.queryPlanner.winningPlan);
print(hospitalesAntes.executionStats.totalDocsExamined);
print(hospitalesAntes.executionStats.nReturned);
print(hospitalesAntes.executionStats.executionTimeMillis);


// Centros de La Paz sin indice

let centrosAntes = db.centros.find(
    { hospitales_vinculados: "CH0041" }
).explain("executionStats");

printjson(centrosAntes.queryPlanner.winningPlan);
print(centrosAntes.executionStats.totalDocsExamined);
print(centrosAntes.executionStats.nReturned);
print(centrosAntes.executionStats.executionTimeMillis);


// 1. Crear indice por municipio y nombre

printjson(db.hospitales.createIndex({ municipio: 1, nombre: 1 }));


// 2. Crear indice por hospitales vinculados

printjson(db.centros.createIndex({ hospitales_vinculados: 1 }));


// Comprobar los indices

printjson(db.hospitales.getIndexes());
printjson(db.centros.getIndexes());


// Hospitales de Madrid con indice

let hospitalesDespues = db.hospitales.find(
    { municipio: "Madrid" }
).sort({ nombre: 1 }).explain("executionStats");

printjson(hospitalesDespues.queryPlanner.winningPlan);
print(hospitalesDespues.executionStats.totalDocsExamined);
print(hospitalesDespues.executionStats.nReturned);
print(hospitalesDespues.executionStats.executionTimeMillis);


// Centros de La Paz con indice

let centrosDespues = db.centros.find(
    { hospitales_vinculados: "CH0041" }
).explain("executionStats");

printjson(centrosDespues.queryPlanner.winningPlan);
print(centrosDespues.executionStats.totalDocsExamined);
print(centrosDespues.executionStats.nReturned);
print(centrosDespues.executionStats.executionTimeMillis);
