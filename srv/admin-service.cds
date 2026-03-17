// Importa el modelo definido en db/schema.cds
// Se usa el alias "db" para referenciar las entidades del modelo de dominio
using com.sap.learning as db from '../db/schema';


// Definición del servicio AdminService
// Este servicio suele utilizarse para operaciones administrativas
// como crear, modificar o eliminar datos.
//
// @(path:'/admin') define la URL base del servicio
// Por lo tanto, las entidades se expondrán bajo:
//
// http://localhost:4004/odata/v4/admin
//
service AdminService @(path : '/admin') {

    // ==========================
    // ENTIDAD BOOKS DEL SERVICIO
    // ==========================
    //
    // "projection on db.Books" significa que esta entidad
    // no es una tabla nueva, sino una vista sobre la entidad
    // Books definida en el modelo de base de datos.
    //
    // Las projections se usan para:
    // - exponer solo ciertos campos
    // - renombrar campos
    // - ocultar información
    // - adaptar el modelo para la API
    //
    entity Books as projection on db.Books;


    // ==========================
    // ENTIDAD AUTHORS DEL SERVICIO
    // ==========================
    //
    // Igual que en Books, esta es una proyección de la entidad
    // Authors definida en db/schema.cds.
    //
    // Esto expone Authors en el servicio AdminService
    // permitiendo operaciones CRUD automáticas.
    //
    entity Authors as projection on db.Authors;

}