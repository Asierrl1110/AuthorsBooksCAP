// Importa la librería principal de CAP
const cds = require('@sap/cds');

// Importa funciones de query del Query Language de CAP
// SELECT → para leer datos
// UPDATE → para modificar datos
const { SELECT, UPDATE } = require('@sap/cds/lib/ql/cds-ql');


// Definición del servicio CatalogService
// Extiende ApplicationService para implementar lógica de negocio
class CatalogService extends cds.ApplicationService {

    // Método que se ejecuta al iniciar el servicio
    init(){

        // Obtiene las entidades expuestas en catalog-service.cds
        const { Books } = this.entities;


        // =================================================
        // AFTER READ
        // =================================================
        //
        // Hook que se ejecuta después de leer libros
        // del catálogo.
        //
        // Se usa para aplicar lógica sobre los datos
        // antes de enviarlos al cliente.
        //
        this.after('READ', Books, this.grantDiscount);


        // =================================================
        // ACTION submitOrder
        // =================================================
        //
        // Se ejecuta cuando el cliente llama a la action
        // submitOrder definida en catalog-service.cds
        //
        // Esta action permite realizar pedidos de libros.
        //
        this.on('submitOrder', this.reduceStock);


        // Inicializa el servicio base
        return super.init();
    }



    // =================================================
    // FUNCIÓN grantDiscount
    // =================================================
    //
    // Esta función añade un mensaje de descuento
    // a los libros con mucho stock.
    //
    grantDiscount(results){

        // results contiene todos los libros leídos
        for(let b of results){

            // Si hay más de 200 unidades en stock
            if (b.stock > 200) {

                // Se modifica el título para indicar descuento
                b.title += '-- 11% Discount!';
            }
        }
    }



    // =================================================
    // ACTION submitOrder
    // =================================================
    //
    // Esta función implementa la lógica de negocio
    // para procesar pedidos de libros.
    //
    async reduceStock(req){

        const { Books } = this.entities;

        // Datos enviados por el cliente
        const { book, quantity } = req.data;



        // ================================================
        // VALIDAR CANTIDAD
        // ================================================
        if(quantity < 1){
            return req.error('INVALID_QUANTITY');
        }



        // ================================================
        // OBTENER LIBRO
        // ================================================
        //
        // SELECT.one → espera un solo resultado
        //
        const b = await SELECT
            .one
            .from(Books)
            .where({ ID: book })
            .columns(b => { b.stock });



        // Si el libro no existe
        if(!b){
            return req.error('BOOK_NOT_FOUND', [book]);
        }



        // ================================================
        // COMPROBAR STOCK
        // ================================================
        let { stock } = b;

        if(quantity > stock){
            return req.error(
                'ORDER_EXCEEDS_STOCK',
                [quantity, stock, book]
            );
        }



        // ================================================
        // ACTUALIZAR STOCK
        // ================================================
        //
        // '-=' es una operación atómica en CAP
        // evita problemas de concurrencia
        //
        await UPDATE(Books)
            .where({ ID: book })
            .with({ stock: { '-=': quantity } });



        // Devuelve el nuevo stock
        return { stock: stock - quantity };
    }

}

// Exporta el servicio para que CAP lo cargue
module.exports = CatalogService;