#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "defs.h"
#include "semaphore.h"

#define SEM_VALUE_MAX 1000000

struct sem {
  int value;             // Cantidad de fichas / ítems disponibles
  int is_open;           // 1 si está creado, 0 si está libre para usar
  struct spinlock lock;  // El patoba que cuida este semáforo en particular
};

// La tabla global: índices del 1 al 64 (el 0 queda sin uso)
struct sem sem_table[65];

void seminit(void) {
  for(int i = 1; i < 65; i++) {
    initlock(&sem_table[i].lock, "semaphore");
    sem_table[i].is_open = 0;
    sem_table[i].value = 0;
  }
}

// Abre y/o inicializa el semáforo “sem” con un valor arbitrario “value”.
int ksem_open(int sem, int value) {
  if (sem < 1 || sem > 64 || value < 0) return 0;
  acquire(&sem_table[sem].lock);
  if (sem_table[sem].is_open) {
    release(&sem_table[sem].lock);
    return 0;
  }
  sem_table[sem].is_open = 1;
  sem_table[sem].value = value;

  release(&sem_table[sem].lock);

  return sem;
}

// libera el semáforo “sem”.
int ksem_close(int sem) {
  if (sem < 1 || sem > 64){
     return 0;}

  acquire(&sem_table[sem].lock);

  if (!sem_table[sem].is_open) {
    release(&sem_table[sem].lock);
    return 0;
  }

  sem_table[sem].is_open = 0;
  sem_table[sem].value = 0;
  
  wakeup(&sem_table[sem]);
  release(&sem_table[sem].lock);

  return sem;
}

//  Libera / señala el semáforo sem: incrementa su contador en 1. 
// Si había procesos bloqueados esperando (porque hicieron sem_down cuando el valor era 0), 
// los despierta para que puedan continuar. El valor puede superar el valor con el que se abrió el semáforo
int ksem_up(int sem) {
if (sem < 1 || sem > 64) {
    return 0;}
  acquire(&sem_table[sem].lock);

  if (!sem_table[sem].is_open || sem_table[sem].value >= SEM_VALUE_MAX) {
    release(&sem_table[sem].lock);
    return 0; }

  sem_table[sem].value++;
  wakeup(&sem_table[sem]);
  release(&sem_table[sem].lock);

  return sem;
}

// Toma / espera el semáforo sem. Si el valor es mayor que 0, lo decrementa en 1 y sigue. 
// Si el valor es 0, el proceso se bloquea hasta que otro proceso haga sem_up 
// (o hasta que el semáforo se cierre). El valor del semáforo nunca puede ser menor a 0.
int ksem_down(int sem) {
 if (sem < 1 || sem > 64) {
    return 0;
  }

  acquire(&sem_table[sem].lock);
  if (!sem_table[sem].is_open) {
    release(&sem_table[sem].lock);
    return 0;}
  while (sem_table[sem].value == 0) {
    sleep(&sem_table[sem], &sem_table[sem].lock);
    if (!sem_table[sem].is_open) {
      release(&sem_table[sem].lock);
      return 0;}
  }
  sem_table[sem].value--;

  release(&sem_table[sem].lock);

  return sem;
}