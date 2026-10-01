#include "kernel/types.h"
#include "user/user.h"

#define SEM_EMPTY 1
#define SEM_FULL  2
#define SEM_MUTEX 3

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

int main(int argc, char *argv[]) {
    int B, N, P, C;
    validate_inputs(argc, argv, &B, &N, &P, &C);

    int sem_empty = sem_open(SEM_EMPTY, B);
    if (sem_empty == 0) {
        printf("ERROR: Error al al abrir el semaforo para SEM_EMPTY");
        exit(1);
    }

    int sem_full = sem_open(SEM_FULL, 0);
    if (sem_full == 0) {
        printf("ERROR: Error al al abrir el semaforo para SEM_FULL");
        exit(1);
    }

    int sem_mutex = sem_open(SEM_MUTEX, 1);
    if (sem_mutex == 0) {
        printf("ERROR: Error al al abrir el semaforo para SEM_MUTEX");
        exit(1);
    }

    int pid = fork();

    if (pid == -1) {
        printf("ERROR: Error al hacer fork()");
        exit(1);  
    } else if (pid > 1) {
        // estoy en el padre
        consumer(); 
    }
    else if (pid == 0) {
        // estoy en el hijo
        productor();
    }

}

int consumer() {

}

int producer() {

}



  /*
 docker run -it --rm -v $(pwd):/home/xv6/xv6-riscv xv6-env-so
 make grade-final
 make clean
 */ 