// Importa las entidades y acciones definidas en el servicio CatalogService
// (no desde la base de datos, sino desde el servicio expuesto en cat-service.cds)
using {
    CatalogService.Authors,
    CatalogService.Books,
    CatalogService.submitOrder
} from './cat-service';


// =====================================================
// REGLAS DE ACCESO PARA AUTHORS
// =====================================================
//
// @readonly significa que esta entidad solo permite
// operaciones de lectura (READ).
//
// CAP bloqueará automáticamente:
// - CREATE
// - UPDATE
// - DELETE
//
annotate Authors with @readonly;


// =====================================================
// REGLAS DE ACCESO PARA BOOKS
// =====================================================
//
// Igual que en Authors, el catálogo solo permite leer
// los libros, pero no modificarlos.
//
// Esto tiene sentido porque el CatalogService normalmente
// es usado por clientes finales.
//
annotate Books with @readonly;


// =====================================================
// REGLAS DE ACCESO PARA LA ACTION submitOrder
// =====================================================
//
// @(requires: 'authenticated-user')
// significa que solo usuarios autenticados pueden
// ejecutar esta acción.
//
// Un usuario anónimo no podrá realizar pedidos.
//
annotate submitOrder with @(requires: 'authenticated-user');