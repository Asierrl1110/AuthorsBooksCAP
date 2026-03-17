// Importa el modelo definido en db/schema.cds
// El alias "db" permite referenciar las entidades del modelo de dominio
using com.sap.learning as db from '../db/schema';


// Definición del servicio CatalogService
// Este servicio normalmente está pensado para ser consumido por clientes
// (por ejemplo una aplicación Fiori o una API pública).
//
// @(path:'/cat') define la URL base del servicio:
// http://localhost:4004/odata/v4/cat
//
service CatalogService @(path: '/cat') {

    // =================================================
    // ENTIDAD BOOKS DEL CATÁLOGO
    // =================================================
    //
    // Esta entidad es una proyección sobre db.Books.
    // A diferencia del AdminService, aquí no se exponen
    // todos los campos sino una vista adaptada al catálogo.
    //
    entity Books as projection on db.Books {

        // Identificador del libro
        ID,

        // Título del libro
        title,

        // Path expression:
        // Navega la asociación Books -> Authors -> name
        // y expone ese valor como "writer"
        author.name as writer,

        // Navega la asociación Books -> Country -> name
        // y expone el nombre del país
        publCountry.name as publCountry,

        // Indica si el libro es tapa dura
        isHardcover,

        // Campo estructurado price
        // Se accede al subcampo amount
        price.amount,

        // Subcampo currency de la estructura price
        price.currency,

        // Stock disponible
        stock,

        // Asociación completa con el autor
        // Permite navegación OData hacia /Books(ID)/author
        author
    };


    // =================================================
    // ENTIDAD AUTHORS DEL CATÁLOGO
    // =================================================
    //
    // También es una proyección de db.Authors
    //
    entity Authors as projection on db.Authors {

        // "*" incluye todos los campos de Authors
        *,

        // Path expression que navega Authors -> Epochs -> name
        // y lo expone como "period"
        epoch.name as period
    }

    // Se excluyen campos automáticos del aspecto "managed"
    // para no exponerlos en la API pública
    excluding {

        // Fecha de creación
        createdAt,

        // Usuario que creó el registro
        createdBy,

        // Fecha de última modificación
        modifiedAt,

        // Usuario que modificó el registro
        modifiedBy
    };


    // =================================================
    // ACCIÓN PERSONALIZADA
    // =================================================
    //
    // submitOrder representa una operación de negocio.
    // Las acciones se usan cuando la operación no encaja
    // en un CRUD normal.
    //
    action submitOrder(

        // ID del libro que se quiere pedir
        book : db.Books:ID,

        // Cantidad de libros solicitados
        quantity : Integer

    ) returns {

        // Devuelve el nuevo stock disponible
        stock : db.Books:stock
    };

}