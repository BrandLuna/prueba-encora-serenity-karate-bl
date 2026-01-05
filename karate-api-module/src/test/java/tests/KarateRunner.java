package tests;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;

import static org.junit.jupiter.api.Assertions.*;

import org.junit.jupiter.api.Test;

class KarateRunner {
    /*
     * Configuración mediante propiedades del sistema (-D):
     * - karate.options: Define qué features ejecutar (default: todos en classpath:tests)
     * - karate.tags: Define qué tags incluir/excluir (default: excluye @ignore)
     *
     * Ejemplos de uso:
     *
     * 1) Ejecutar todos los tests (comportamiento por defecto):
     * mvn test
     *
     * 2) Ejecutar solo tests con tag específico:
     * mvn test -Dkarate.tags="@smoke"
     *
     * 3) Ejecutar un feature específico:
     * mvn test -Dkarate.options="classpath:tests/users/parabank-2.feature"
     *
     * 4) Combinar path y tags:
     * mvn test -Dkarate.options="classpath:tests/users" -Dkarate.tags="@smoke"
     */

    @Test
    void testParallel() {
        // Obtiene el path de los features a ejecutar desde la propiedad del sistema
        // Si no se define -Dkarate.options, usa "classpath:tests" (todos los features)
        String path = System.getProperty("karate.options", "classpath:tests/features/parabank-tests.feature");

        // Obtiene los tags para filtrar qué scenarios ejecutar
        // Si no se define -Dkarate.tags, usa "~@ignore" (excluye scenarios con @ignore)
        // El símbolo ~ significa "NOT" en sintaxis de tags de Karate
        String tags = System.getProperty("karate.tags", "parabank");

        // Configura y ejecuta el runner de Karate
        Results results = Runner.path(path)          // Define qué features ejecutar
                .tags(tags)                          // Aplica filtros por tags
                .parallel(1);                        // Ejecuta en paralelo con 5 threads

        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
