
db = db.getSiblingDB("sanidad_madrid");

// Recuento de documentos

print(db.hospitales.countDocuments());
print(db.centros.countDocuments());
print(db.especialidades.countDocuments());

// Ejemplo de cada coleccion

printjson(db.hospitales.findOne());
printjson(db.centros.findOne());
printjson(db.especialidades.findOne());

// Asociaciones hospitalarias

printjson(db.hospitales.aggregate([
    { $unwind: "$especialidades" },
    { $count: "total_asociaciones" }
]).toArray());

// Asociaciones perifericas

printjson(db.centros.aggregate([
    { $unwind: "$especialidades" },
    { $count: "total_asociaciones" }
]).toArray());

// Vinculaciones administrativas

printjson(db.centros.aggregate([
    { $unwind: "$hospitales_vinculados" },
    { $count: "total_vinculaciones" }
]).toArray());

// Referencias de especialidades en hospitales

printjson(db.hospitales.aggregate([
    { $unwind: "$especialidades" },
    { $lookup: {
        from: "especialidades",
        localField: "especialidades.id_especialidad",
        foreignField: "_id",
        as: "comprobacion"
    }},
    { $match: { comprobacion: [] } }
]).toArray());

// Referencias de especialidades en centros

printjson(db.centros.aggregate([
    { $unwind: "$especialidades" },
    { $lookup: {
        from: "especialidades",
        localField: "especialidades.id_especialidad",
        foreignField: "_id",
        as: "comprobacion"
    }},
    { $match: { comprobacion: [] } }
]).toArray());

// Referencias de hospitales vinculados

printjson(db.centros.aggregate([
    { $unwind: "$hospitales_vinculados" },
    { $lookup: {
        from: "hospitales",
        localField: "hospitales_vinculados",
        foreignField: "_id",
        as: "comprobacion"
    }},
    { $match: { comprobacion: [] } }
]).toArray());
