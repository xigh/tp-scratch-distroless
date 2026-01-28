// main.rs - Serveur HTTP minimal pour image scratch Rust
// Resultat: ~3 MB, 0 CVE, pas de shell

use std::io::{Read, Write};
use std::net::{TcpListener, TcpStream};
use std::env;

fn handle_client(mut stream: TcpStream) {
    let mut buffer = [0; 1024];
    if stream.read(&mut buffer).is_err() {
        return;
    }

    let request = String::from_utf8_lossy(&buffer);
    let path = request.lines()
        .next()
        .and_then(|line| line.split_whitespace().nth(1))
        .unwrap_or("/");

    let hostname = hostname::get()
        .map(|h| h.to_string_lossy().to_string())
        .unwrap_or_else(|_| "unknown".to_string());

    let (status, content_type, body) = match path {
        "/health" => (
            "200 OK",
            "text/plain",
            "OK\n".to_string()
        ),
        "/info" => (
            "200 OK",
            "application/json",
            format!("{{\"hostname\":\"{}\",\"image\":\"scratch\",\"language\":\"rust\"}}\n", hostname)
        ),
        _ => (
            "200 OK",
            "text/plain",
            format!("Hello from {} (Rust scratch)!\n", hostname)
        ),
    };

    let response = format!(
        "HTTP/1.1 {}\r\nContent-Type: {}\r\nContent-Length: {}\r\n\r\n{}",
        status,
        content_type,
        body.len(),
        body
    );

    let _ = stream.write_all(response.as_bytes());
}

fn main() {
    let port = env::var("PORT").unwrap_or_else(|_| "8080".to_string());
    let addr = format!("0.0.0.0:{}", port);

    let listener = TcpListener::bind(&addr).expect("Failed to bind");
    println!("Server starting on :{}...", port);

    for stream in listener.incoming() {
        match stream {
            Ok(stream) => handle_client(stream),
            Err(e) => eprintln!("Connection failed: {}", e),
        }
    }
}
