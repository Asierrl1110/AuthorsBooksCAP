// Importa las entidades expuestas en el servicio AdminService
// (no desde la base de datos, sino desde el propio servicio)
using {
    AdminService.Authors,
    AdminService.Books
} from './admin-service';


// =======================================================
// REGLAS DE AUTORIZACIÓN PARA BOOKS
// =======================================================
//
// annotate permite añadir anotaciones a entidades
// ya definidas en otro archivo.
//
// Aquí se añaden reglas de acceso (security rules)
// mediante la anotación @restrict.
//
annotate Books with @(restrict: [

    // ---------------------------------------------------
    // REGLA 1
    // ---------------------------------------------------
    //
    // Solo usuarios con rol "admin" pueden borrar libros
    // y SOLO si el stock es 0
    //
    {
        grant: ['DELETE'],   // operación permitida
        to: 'admin',         // rol requerido
        where: 'stock = 0'   // condición adicional
    },


    // ---------------------------------------------------
    // REGLA 2
    // ---------------------------------------------------
    //
    // Los usuarios con rol "admin" pueden:
    // - leer libros
    // - crear libros
    // - modificar libros
    //
    {
        grant: [
            'READ',
            'CREATE',
            'UPDATE'
        ],
        to: 'admin'
    }

]);



// =======================================================
// REGLAS DE AUTORIZACIÓN PARA AUTHORS
// =======================================================
//
// @(requires:'admin')
// significa que cualquier operación sobre Authors
// requiere el rol "admin".
//
annotate Authors with @(requires: 'admin');