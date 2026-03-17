// Namespace del modelo.
// Sirve para agrupar todas las entidades bajo un mismo identificador
// y evitar conflictos de nombres con otros modelos.
namespace com.sap.learning;


// Importación de aspectos y tipos reutilizables desde la librería estándar de CAP
using {
    cuid,        // aspecto que añade automáticamente un campo ID (UUID) como clave primaria
    managed,     // añade campos de auditoría: createdAt, createdBy, modifiedAt, modifiedBy
    Currency,    // tipo reutilizable para monedas
    Country,     // tipo reutilizable para países
    sap.common.CodeList  // tipo base para listas de códigos (value help)
} from '@sap/cds/common';


// ==========================
// ENTIDAD BOOKS
// ==========================
// Representa los libros del sistema.
entity Books : cuid, managed {

    // Título del libro
    // localized -> permite traducciones (CAP crea una tabla Books_texts)
    // String(255) -> longitud máxima
    // @mandatory -> campo obligatorio
    title       : localized String(255) @mandatory;

    // Asociación con la entidad Authors
    // @mandatory -> el libro debe tener autor
    // @assert.target -> CAP valida que el autor exista
    author      : Association to Authors @mandatory @assert.target;

    // Género del libro
    // Usa el tipo enum definido más abajo
    // @assert.range -> valida que el valor esté dentro del enum
    genre       : Genre @assert.range: true;

    // País de publicación
    // Tipo reutilizable de CAP que referencia una lista de países
    publCountry : Country;

    // Número de libros disponibles en stock
    // Tipo personalizado definido más abajo
    // default 0 -> valor inicial si no se especifica
    stock       : NoOfBooks default 0;

    // Precio estructurado (amount + currency)
    price       : Price;

    // Indica si el libro es tapa dura
    isHardcover : Boolean;
}


// ==========================
// ENUMERACIÓN GENRE
// ==========================
// Define los posibles géneros de libro.
type Genre : Integer enum {

    // Ficción
    fiction = 1;

    // No ficción
    non_fiction = 2;
}


// ==========================
// TIPO PERSONALIZADO
// ==========================
// Representa la cantidad de libros.
// Se define como Integer para mejorar la semántica del modelo.
type NoOfBooks : Integer;


// ==========================
// TIPO ESTRUCTURADO PRICE
// ==========================
// Representa el precio de un libro.
// Se modela como estructura para separar importe y moneda.
type Price {

    // Importe numérico
    amount   : Decimal;

    // Moneda (tipo reutilizable de CAP)
    currency : Currency;
}


// ==========================
// ENTIDAD AUTHORS
// ==========================
// Representa los autores de los libros.
entity Authors : cuid, managed {

    // Nombre del autor
    // obligatorio
    name        : String(100) @mandatory;

    // Fecha de nacimiento
    dateOfBirth : Date;

    // Fecha de fallecimiento
    dateOfDeath : Date;

    // Asociación con la época literaria
    // @assert.target -> valida que la época exista
    epoch       : Association to Epochs @assert.target;

    // Asociación inversa a Books
    // "to many" porque un autor puede tener varios libros
    books       : Association to many Books
                      // condición de la relación
                      on books.author = $self;
}


// ==========================
// ENTIDAD EPOCHS
// ==========================
// Representa épocas literarias (ej. Romanticismo, Modernismo, etc.)
entity Epochs : CodeList {

    // ID entero usado como clave
    key ID : Integer;
}


// ==========================
// CONTROL DE CONCURRENCIA (ETags)
// ==========================

// Se usa el campo modifiedAt como ETag para evitar "lost updates"
// (cuando dos usuarios modifican el mismo registro).

annotate Books with {

    // Cada vez que se modifica el registro,
    // cambia el valor del ETag y CAP puede detectar conflictos.
    modifiedAt @odata.etag
}


annotate Authors with {

    // Lo mismo para Authors
    modifiedAt @odata.etag
}