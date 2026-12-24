
db = db.getSiblingDB("sanidad_madrid");

// 1. Contar hospitales y centros por municipio

printjson(db.hospitales.aggregate([
    { $project: { municipio: 1, tipo: "hospital" } },
    { $unionWith: {
        coll: "centros",
        pipeline: [
            { $project: { municipio: 1, tipo: "centro" } }
        ]
    }},
    { $group: {
        _id: "$municipio",
        hospitales: { $sum: { $cond: [{ $eq: ["$tipo", "hospital"] }, 1, 0] } },
        centros: { $sum: { $cond: [{ $eq: ["$tipo", "centro"] }, 1, 0] } }
    }},
    { $sort: { _id: 1 } }
]).toArray());


// 2. Contar los centros vinculados a cada hospital

printjson(db.hospitales.aggregate([
    { $lookup: {
        from: "centros",
        localField: "_id",
        foreignField: "hospitales_vinculados",
        as: "centros"
    }},
    { $project: {
        nombre: 1,
        num_centros: { $size: "$centros" },
        centros: "$centros.nombre"
    }},
    { $sort: { num_centros: -1, nombre: 1 } }
]).toArray());


// 3. Contar especialidades distintas por area en cada hospital

printjson(db.hospitales.aggregate([
    { $unwind: "$especialidades" },
    { $group: {
        _id: { hospital: "$nombre", area: "$especialidades.area_asistencial" },
        especialidades: { $addToSet: "$especialidades.id_especialidad" }
    }},
    { $project: {
        _id: 0,
        hospital: "$_id.hospital",
        area: "$_id.area",
        num_especialidades: { $size: "$especialidades" }
    }},
    { $sort: { hospital: 1, area: 1 } }
]).toArray());


// 4. Contar los hospitales que ofrecen cada especialidad

printjson(db.hospitales.aggregate([
    { $unwind: "$especialidades" },
    { $group: {
        _id: "$especialidades.id_especialidad",
        hospitales: { $addToSet: "$_id" }
    }},
    { $lookup: {
        from: "especialidades",
        localField: "_id",
        foreignField: "_id",
        as: "especialidad"
    }},
    { $unwind: "$especialidad" },
    { $project: {
        nombre: "$especialidad.nombre",
        num_hospitales: { $size: "$hospitales" }
    }},
    { $sort: { num_hospitales: -1, nombre: 1 } }
]).toArray());


// Comparar asociaciones y especialidades distintas

printjson(db.hospitales.aggregate([
    { $unwind: "$especialidades" },
    { $group: {
        _id: null,
        asociaciones: { $sum: 1 },
        especialidades: { $addToSet: "$especialidades.id_especialidad" }
    }},
    { $project: {
        _id: 0,
        asociaciones: 1,
        especialidades_distintas: { $size: "$especialidades" }
    }}
]).toArray());
