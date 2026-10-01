#include "kernel/types.h"
#include "user/user.h"

#define CON_TURNO 1
#define SIN_TURNO 0

// Función auxiliar
static int sem_get(int value) {
    for (int id = 1; id < 65; id++) {
        if (sem_open(id, value) > 0) {
            return id;
        }
    }
    return 0;
}

int main(int argc, char *argv[]) {
    if (argc < 2) {
        printf("ERROR: debe ingresar el numero de rounds\n");
        exit(1);
    }
    
    int n = atoi(argv[1]);
    if (n <= 1) {
        printf("ERROR: El numero de rounds tiene que ser mayor a 1\n");
        exit(1);
    }

    // Pedimos 2 semáforos libres
    int sem_ping = sem_get(CON_TURNO);
    int sem_pong = sem_get(SIN_TURNO);

    if (sem_ping == 0 || sem_pong == 0) {
        printf("ERROR: No se pudieron asignar semáforos\n");
        exit(1);
    }

    // Crear el proceso hijo con fork()
    int pid = fork();

    if (pid < 0) {
        printf("ERROR: fallo el fork\n");
        exit(1);
    }

    if (pid == 0) {
        // Hijo (imprime "pong")
        for (int i = 0; i < n; i++) {
            sem_down(sem_pong);
            printf("pong\n");
            sem_up(sem_ping);
        }
        exit(0);
    } else {
        // Padre (imprime "ping")
        for (int i = 0; i < n; i++) {
            sem_down(sem_ping);
            printf("ping\n");
            sem_up(sem_pong);
        }
        
        // Esperamos que el hijo termine antes de continuar
        wait(0);

        // Liberamos semáforos al terminar
        sem_close(sem_ping);
        sem_close(sem_pong);
    }

    exit(0);
}