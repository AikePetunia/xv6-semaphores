#include "kernel/types.h"
#include "user/user.h"

#define SEM_EMPTY 1
#define SEM_FULL  2
#define SEM_MUTEX 3

void consumer(int sem_full, int sem_mutex, int sem_empty) {
    sem_down(sem_full);
    sem_down(sem_mutex);
    printf("consume pid=%d\n", getpid());
    sem_up(sem_mutex);
    sem_up(sem_empty);
}

void productor(int sem_full, int sem_mutex, int k, int sem_empty) {
    sem_down(sem_empty);
    sem_down(sem_mutex);
    printf("produce %d pid=%d\n", k, getpid());
    sem_up(sem_mutex);
    sem_up(sem_full);
}

void validate_inputs(int argc, char *argv[], int *B, int *N, int *P, int *C) {
    if (argc != 3 && argc != 5) {
        printf("ERROR: uso: prodcons B N | prodcons B N P C\n");
        exit(1);
    }

    *B = atoi(argv[1]);
    *N = atoi(argv[2]);
    *P = 1;
    *C = 1;
    
    if (argc == 5) {
        *P = atoi(argv[3]);
        *C = atoi(argv[4]);
    }

    if (*B < 1 || *N < 1 || *P < 1 || *C < 1) {
        printf("ERROR: B y N deben ser enteros >= 1\n");
        exit(1);
    }
}

int main(int argc, char *argv[]){
    int B, N, P, C;
    validate_inputs(argc, argv, &B, &N, &P, &C);

    int sem_empty = sem_open(SEM_EMPTY, B);
    if (sem_empty == 0) {
        printf("ERROR: al abrir el semaforo SEM_EMPTY\n");
        exit(1);
    }

    int sem_full = sem_open(SEM_FULL, 0);
    if (sem_full == 0) {
        printf("ERROR: al abrir el semaforo SEM_FULL\n");
        sem_close(sem_empty);
        exit(1);
    }

    int sem_mutex = sem_open(SEM_MUTEX, 1);
    if (sem_mutex == 0) {
        printf("ERROR: al abrir el semaforo SEM_MUTEX\n");
        sem_close(sem_empty);
        sem_close(sem_full);
        exit(1);
    }

    int pid = fork();

    if (pid < 0) {
        printf("ERROR: fallo el fork\n");
        sem_close(sem_empty);
        sem_close(sem_full);
        sem_close(sem_mutex);
        exit(1);
    }

    if (pid == 0) {
        // Hijo (consumidor)
        for (int i = 0; i < N; i++) {
            consumer(sem_full, sem_mutex, sem_empty);
        }
        exit(0);
    } else {
        // Padre (productor)
        for (int k = 1; k <= N; k++) {
            productor(sem_full, sem_mutex, k, sem_empty);
        }

        // Esperar a que el consumidor (el hijo) termine
        wait(0);

        // Liberar semáforos para nuevos usos
        sem_close(sem_empty);
        sem_close(sem_full);
        sem_close(sem_mutex);
    }

    exit(0);
}

