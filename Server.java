// Server.java - Serveur HTTP minimal pour image distroless Java
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpExchange;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.time.Instant;

public class Server {
    public static void main(String[] args) throws IOException {
        int port = Integer.parseInt(System.getenv().getOrDefault("PORT", "8080"));

        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);

        // Handler principal
        server.createContext("/", exchange -> {
            String hostname = System.getenv().getOrDefault("HOSTNAME", "unknown");
            String response = String.format(
                "Hello from %s (distroless Java)!\nTime: %s\n",
                hostname, Instant.now()
            );
            sendResponse(exchange, 200, response);
        });

        // Health check
        server.createContext("/health", exchange -> {
            sendResponse(exchange, 200, "OK\n");
        });

        // Info endpoint
        server.createContext("/info", exchange -> {
            String hostname = System.getenv().getOrDefault("HOSTNAME", "unknown");
            String json = String.format(
                "{\"hostname\":\"%s\",\"image\":\"distroless\",\"language\":\"java\",\"version\":\"%s\"}\n",
                hostname, System.getProperty("java.version")
            );
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            sendResponse(exchange, 200, json);
        });

        server.setExecutor(null);
        server.start();
        System.out.println("Server starting on :" + port + "...");
    }

    private static void sendResponse(HttpExchange exchange, int code, String response) throws IOException {
        byte[] bytes = response.getBytes();
        exchange.sendResponseHeaders(code, bytes.length);
        try (OutputStream os = exchange.getResponseBody()) {
            os.write(bytes);
        }
    }
}
