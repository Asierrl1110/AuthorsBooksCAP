// Importa la librería principal de CAP
// Esta librería permite acceder al framework de servicios,
// base de datos, eventos, entidades, etc.
const cds = require('@sap/cds');


// Definición de la clase AdminService
// Extiende de ApplicationService, que es la clase base
// para implementar lógica de negocio en servicios CAP.
//
// Esta clase se ejecuta automáticamente cuando el servicio
// definido en admin-service.cds se inicia.
//
class AdminService extends cds.ApplicationService {

    // Método init()
    // Se ejecuta cuando el servicio se inicializa.
    // Aquí es donde normalmente se registran handlers,
    // validaciones, lógica de negocio, etc.
    init() {

        // Obtiene las entidades definidas en el servicio
        // (las que aparecen en admin-service.cds)
        //
        // En este caso:
        // entity Authors as projection on db.Authors;
        //
        const { Authors } = this.entities;


        // =================================================
        // HOOK BEFORE PARA VALIDACIONES
        // =================================================
        //
        // before(eventos, entidad, handler)
        //
        // Este hook se ejecuta ANTES de que CAP procese
        // una operación sobre la base de datos.
        //
        // Aquí registramos una validación para:
        //
        // CREATE → cuando se crea un autor
        // UPDATE → cuando se modifica un autor
        //
        // Si se detecta un error, se cancela la operación.
        //
        this.before(['CREATE', 'UPDATE'], Authors, this.validateLifeData);


        // Llama al init() original de ApplicationService
        // Es obligatorio para que CAP termine de inicializar
        // correctamente el servicio.
        return super.init();
    }



    // =================================================
    // FUNCIÓN DE VALIDACIÓN DE FECHAS DE VIDA
    // =================================================
    //
    // Esta función valida que la fecha de muerte
    // no sea anterior a la fecha de nacimiento.
    //
    validateLifeData(req) {

        // Obtiene los datos enviados en la petición
        const { dateOfBirth, dateOfDeath } = req.data;


        // Si alguno de los campos no existe,
        // no se realiza la validación
        if(!dateOfBirth || !dateOfDeath){
            return;
        }


        // Convierte las fechas recibidas en objetos Date
        const birth = new Date(dateOfBirth);
        const dead = new Date(dateOfDeath);


        // Si la fecha de muerte es anterior al nacimiento,
        // se lanza un error de negocio
        if(dead < birth){

            // req.error genera un error OData
            // y cancela la operación en la base de datos
            //
            // 'DEATH_BEFORE_BIRTH' es un código de error
            // que puede mapearse a mensajes i18n.
            //
            req.error('DEATH_BEFORE_BIRTH', {
                dateOfDeath,
                dateOfBirth
            });
        }
    }

}


// Exporta la clase para que CAP pueda cargar el servicio
module.exports = AdminService;