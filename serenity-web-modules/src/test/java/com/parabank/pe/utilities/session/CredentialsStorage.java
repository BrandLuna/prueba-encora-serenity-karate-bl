package com.parabank.pe.utilities.session;

import org.json.JSONObject;

import java.nio.file.Files;
import java.nio.file.Paths;

public class CredentialsStorage {

    private static final String JSON_PATH = "../test-data/credentials.json";

    /**
     * Guarda las credenciales del usuario en un archivo JSON
     *
     * @param username Username generado
     * @param password Password del usuario
     */
    public static void saveCredentials(String username, String password) {
        try {
            // Crear directorio si no existe
            Files.createDirectories(Paths.get("../test-data"));

            // Crear objeto JSON
            JSONObject credentials = new JSONObject();
            credentials.put("username", username);
            credentials.put("password", password);
            credentials.put("timestamp", System.currentTimeMillis());

            // Guardar archivo con formato legible
            Files.write(
                    Paths.get(JSON_PATH),
                    credentials.toString(4).getBytes() // 4 = indentación
            );

            System.out.println("Credenciales guardadas en: " + JSON_PATH);
            System.out.println("Username: " + username);
        } catch (Exception e) {
            throw new RuntimeException("Error guardando credenciales en JSON", e);
        }
    }

    /**
     * Carga las credenciales desde el archivo JSON
     *
     * @return JSONObject con las credenciales
     */
    public static JSONObject loadCredentials() {
        try {
            String content = new String(Files.readAllBytes(Paths.get(JSON_PATH)));
            return new JSONObject(content);
        } catch (Exception e) {
            throw new RuntimeException("Error cargando credenciales desde JSON", e);
        }
    }

    /*
      Guarda información adicional del usuario (customerId, accountId, etc.)
      @param key Clave a guardar
      @param value Valor a guardar
     */
    public static void saveAdditionalData(String key, String value) {
        try {
            JSONObject credentials = loadCredentials();
            credentials.put(key, value);

            Files.write(
                    Paths.get(JSON_PATH),
                    credentials.toString(4).getBytes()
            );

            System.out.println("Dato adicional guardado: " + key + " = " + value);
        } catch (Exception e) {
            throw new RuntimeException("Error guardando dato adicional en JSON", e);
        }
    }
}

