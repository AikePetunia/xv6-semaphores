void seminit(void);

// Abre y/o inicializa el semáforo “sem” con un valor arbitrario “value”.
int ksem_open(int sem, int value);

// libera el semáforo “sem”.
int ksem_close(int sem);

//  Libera / señala el semáforo sem: incrementa su contador en 1. 
// Si había procesos bloqueados esperando (porque hicieron sem_down cuando el valor era 0), 
// los despierta para que puedan continuar. El valor puede superar el valor con el que se abrió el semáforo
int ksem_up(int sem);

// Toma / espera el semáforo sem. Si el valor es mayor que 0, lo decrementa en 1 y sigue. 
// Si el valor es 0, el proceso se bloquea hasta que otro proceso haga sem_up 
// (o hasta que el semáforo se cierre). El valor del semáforo nunca puede ser menor a 0.
int ksem_down(int sem);