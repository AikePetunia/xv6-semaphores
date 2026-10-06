#include "kernel/types.h"
#include "user/user.h"

// Función auxiliar
static int sem_get(int value) {
    for (int id = 1; id < 65; id++) {
        if (sem_open(id, value) > 0) {
            return id;
        }
    }
    return 0;
}

int main(int argc, char *argv[]){
    if(argc < 3){
        printf("ERROR: uso: prodcons B N");
        exit(1);
    }

    int b = atoi(argv[1]);
    int n = atoi(argv[2]);
    if(b < 1 || n < 1){
        printf("ERROR: B y N deben ser enteros >= 1");
        exit(1);
    }

    // Pedimos 3 semáforos libres
    int sem_empty = sem_get(b);
    int sem_full = sem_get(0);
    int sem_mutex = sem_get(1);

    if (sem_empty == 0 || sem_full == 0 || sem_mutex == 0) {
        printf("ERROR: No se pudieron asignar semáforos\n");
        exit(1);
    }

    // Crear el proceso hijo con fork()
    int pid = fork();

    if (pid < 0) {
        printf("ERROR: fallo el fork\n");
        sem_close(sem_empty);
        sem_close(sem_full);
        sem_close(sem_mutex);
        exit(1);
    }

    if(pid == 0){
        // Hijo (consumidor)
        for(int i = 0; i < n; i++){
            sem_down(sem_full);
            sem_down(sem_mutex);
            printf("consume %d pid=%d\n", i, getpid());
            sem_up(sem_mutex);
            sem_up(sem_empty);
        }
        exit(0);
    } else {
        // Padre (productor)
        for(int i = 0; i < n; i++){
            sem_down(sem_empty);
            sem_down(sem_mutex);
            printf("produce %d pid=%d\n", i, getpid());
            sem_up(sem_mutex);
            sem_up(sem_full);
        }

        // Esperamos que el hijo termine antes de continuar
        wait(0);

        // Liberamos semáforos al terminar
        sem_close(sem_empty);
        sem_close(sem_full);
        sem_close(sem_mutex);
    }
    exit(0);
}