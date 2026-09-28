// sysproc.c se desampaqueta y validan argumentos
// lo que hay en sysproc.c, son adaptadores que extraen los registros del procesador con argint() y 
// no cargan con toda la lógica pesada del sistema operativo. 
#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "semaphore.h"

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  exit(n);
  return 0;  // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return fork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return wait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int n;

  argint(0, &n);
  addr = myproc()->sz;
  if(growproc(n) < 0)
    return -1;
  return addr;
}

uint64
sys_sleep(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  acquire(&tickslock);
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}


/*
sem_open(sem, value) (Inicialización): Le dice al kernel: "creá o abrí este semáforo y asignale un contador inicial de value" (por ejemplo, value = 1 para un mutex, value = B para lugares vacíos, o value = 0 para ítems disponibles).   
sem_up(sem) (Incremento de a 1): Por definición, up (o la operación $V$) solo hace una cosa: sumar exactamente 1 al contador y despertar a alguien si estaba esperando. No le pasás un valor porque la operación siempre incrementa en una unidad.   
sem_down(sem) (Decremento de a 1): Por definición, down (o la operación $P$) solo hace lo opuesto: esperar si el valor es 0, o restar exactamente 1 si hay crédito disponible. Siempre toma una unidad a la vez.   
sem_close(sem) (Destrucción / Cierre): Simplemente destruye o libera el recurso asignado a ese identificador. Solo necesita saber cuál semáforo cerrar.
*/
uint64 sys_sem_open(void) {
  int sem, value;

  // el valor se guarda en sem/value. argint por si solo devuelve void
  argint(0, &sem); 
  argint(1, &value);

  // sem fuera de rango; value < 0; el semáforo ya estaba abierto.
  if (sem < 1 || sem > 64 || value < 0)
    return 0;

    // llamar logica de sem
  return ksem_open(sem, value);
}

uint64
sys_sem_close(void)
{
  int sem;
  argint(0, &sem);

  //sem fuera de rango; el semáforo no estaba abierto.
  if (sem < 1 || sem > 64) {
      return 0;
    }
  return  ksem_close(sem);
}

uint64
sys_sem_down(void)
{
  int sem;
  argint(0, &sem);

  //sem fuera de rango; semáforo no abierto; o fue cerrado mientras el
  // proceso esperaba (debe despertar y fallar).
  if (sem < 1 || sem > 64 )
      return 0;
  
  return  ksem_down(sem);
}


uint64
sys_sem_up(void)
{
  int sem;
  argint(0, &sem);

  // sem fuera de rango; semáforo no abierto; valor ya igual a SEM_VALUE_MAX (usar 1 000 000).
    if (sem < 1 || sem > 64)
      return 0;

  return  ksem_up(sem);
}
