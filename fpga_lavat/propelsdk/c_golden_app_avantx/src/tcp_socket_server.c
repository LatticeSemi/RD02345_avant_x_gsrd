#include "lwip/sockets.h"
#include "lwip/sys.h"
#include "FreeRTOS.h"
#include "task.h"
#include <string.h>
#include <stdio.h>

#define TCP_SERVER_PORT     5000
#define RECV_BUF_SIZE       1460
#define SERVER_TASK_STACK   1024
#define SERVER_TASK_PRIO    (tskIDLE_PRIORITY + 2)

static void tcp_socket_server_task(void *arg)
{
    int server_sock, client_sock;
    struct sockaddr_in server_addr, client_addr;
    socklen_t client_addr_len;
    char recv_buf[RECV_BUF_SIZE];
    int bytes_received;

    (void)arg;

    /* Step 1: Create a TCP socket */
    server_sock = socket(AF_INET, SOCK_STREAM, 0);
    if (server_sock < 0) {
        printf("Error: Could not create socket\r\n");
        for (;;) {
            vTaskDelay(portMAX_DELAY);
        }
    }

    /* Allow port reuse (in case of quick restart) */
    int opt = 1;
    setsockopt(server_sock, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));

    /* Step 2: Bind the socket to port 5000 on all interfaces */
    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_addr.s_addr = htonl(INADDR_ANY);
    server_addr.sin_port = htons(TCP_SERVER_PORT);

    if (bind(server_sock, (struct sockaddr *)&server_addr, sizeof(server_addr)) < 0) {
        printf("Error: Could not bind to port %d\r\n", TCP_SERVER_PORT);
        close(server_sock);
        for (;;) {
            vTaskDelay(portMAX_DELAY);
        }
    }

    /* Step 3: Start listening (queue up to 1 pending connection) */
    if (listen(server_sock, 1) < 0) {
        printf("Error: Could not listen\r\n");
        close(server_sock);
        for (;;) {
            vTaskDelay(portMAX_DELAY);
        }
    }

    printf("TCP Socket Server: Listening on port %d\r\n", TCP_SERVER_PORT);

    /* Main server loop: accept connections forever */
    while (1) {
        /* Step 4: Wait for a client (PuTTY) to connect */
        client_addr_len = sizeof(client_addr);
        client_sock = accept(server_sock, (struct sockaddr *)&client_addr, &client_addr_len);

        if (client_sock < 0) {
            printf("Error: accept failed\r\n");
            continue;
        }

        printf("TCP Socket Server: Client connected\r\n");

        /* Send a welcome message to PuTTY */
        const char *welcome = "Welcome to RISC-V TCP Server!\r\n";
        send(client_sock, welcome, strlen(welcome), 0);

        /* Step 5: Echo loop -- read from PuTTY, send it back */
        while (1) {
            bytes_received = recv(client_sock, recv_buf, sizeof(recv_buf) - 1, 0);

            if (bytes_received <= 0) {
                /* Client disconnected or error */
                printf("TCP Socket Server: Client disconnected\r\n");
                break;
            }

            /* Null-terminate for safety and echo back */
            recv_buf[bytes_received] = '\0';
            send(client_sock, recv_buf, bytes_received, 0);
        }

        /* Step 6: Close this client connection, go back to waiting */
        close(client_sock);
    }

    /* Never reached, but good practice */
    close(server_sock);
    for (;;) {
        vTaskDelay(portMAX_DELAY);
    }
}

void tcp_socket_server_init(void)
{
    xTaskCreate(tcp_socket_server_task,
                "TCPSrv",
                SERVER_TASK_STACK,
                NULL,
                SERVER_TASK_PRIO,
                NULL);
}
