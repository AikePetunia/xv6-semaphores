
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	00009117          	auipc	sp,0x9
    80000004:	a1010113          	addi	sp,sp,-1520 # 80008a10 <stack0>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	addi	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	078000ef          	jal	8000008e <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
// at timervec in kernelvec.S,
// which turns them into software interrupts for
// devintr() in trap.c.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e406                	sd	ra,8(sp)
    80000020:	e022                	sd	s0,0(sp)
    80000022:	0800                	addi	s0,sp,16
// which hart (core) is this?
static inline uint64
r_mhartid()
{
  uint64 x;
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    80000024:	f14027f3          	csrr	a5,mhartid
  // each CPU has a separate source of timer interrupts.
  int id = r_mhartid();
    80000028:	2781                	sext.w	a5,a5

  // ask the CLINT for a timer interrupt.
  int interval = 1000000; // cycles; about 1/10th second in qemu.
  *(uint64*)CLINT_MTIMECMP(id) = *(uint64*)CLINT_MTIME + interval;
    8000002a:	0037961b          	slliw	a2,a5,0x3
    8000002e:	02004737          	lui	a4,0x2004
    80000032:	963a                	add	a2,a2,a4
    80000034:	0200c737          	lui	a4,0x200c
    80000038:	ff873703          	ld	a4,-8(a4) # 200bff8 <_entry-0x7dff4008>
    8000003c:	000f46b7          	lui	a3,0xf4
    80000040:	24068693          	addi	a3,a3,576 # f4240 <_entry-0x7ff0bdc0>
    80000044:	9736                	add	a4,a4,a3
    80000046:	e218                	sd	a4,0(a2)

  // prepare information in scratch[] for timervec.
  // scratch[0..2] : space for timervec to save registers.
  // scratch[3] : address of CLINT MTIMECMP register.
  // scratch[4] : desired interval (in cycles) between timer interrupts.
  uint64 *scratch = &timer_scratch[id][0];
    80000048:	00279713          	slli	a4,a5,0x2
    8000004c:	973e                	add	a4,a4,a5
    8000004e:	070e                	slli	a4,a4,0x3
    80000050:	00009797          	auipc	a5,0x9
    80000054:	88078793          	addi	a5,a5,-1920 # 800088d0 <timer_scratch>
    80000058:	97ba                	add	a5,a5,a4
  scratch[3] = CLINT_MTIMECMP(id);
    8000005a:	ef90                	sd	a2,24(a5)
  scratch[4] = interval;
    8000005c:	f394                	sd	a3,32(a5)
}

static inline void 
w_mscratch(uint64 x)
{
  asm volatile("csrw mscratch, %0" : : "r" (x));
    8000005e:	34079073          	csrw	mscratch,a5
  asm volatile("csrw mtvec, %0" : : "r" (x));
    80000062:	00006797          	auipc	a5,0x6
    80000066:	d0e78793          	addi	a5,a5,-754 # 80005d70 <timervec>
    8000006a:	30579073          	csrw	mtvec,a5
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000006e:	300027f3          	csrr	a5,mstatus

  // set the machine-mode trap handler.
  w_mtvec((uint64)timervec);

  // enable machine-mode interrupts.
  w_mstatus(r_mstatus() | MSTATUS_MIE);
    80000072:	0087e793          	ori	a5,a5,8
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000076:	30079073          	csrw	mstatus,a5
  asm volatile("csrr %0, mie" : "=r" (x) );
    8000007a:	304027f3          	csrr	a5,mie

  // enable machine-mode timer interrupts.
  w_mie(r_mie() | MIE_MTIE);
    8000007e:	0807e793          	ori	a5,a5,128
  asm volatile("csrw mie, %0" : : "r" (x));
    80000082:	30479073          	csrw	mie,a5
}
    80000086:	60a2                	ld	ra,8(sp)
    80000088:	6402                	ld	s0,0(sp)
    8000008a:	0141                	addi	sp,sp,16
    8000008c:	8082                	ret

000000008000008e <start>:
{
    8000008e:	1141                	addi	sp,sp,-16
    80000090:	e406                	sd	ra,8(sp)
    80000092:	e022                	sd	s0,0(sp)
    80000094:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000096:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000009a:	7779                	lui	a4,0xffffe
    8000009c:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdcabf>
    800000a0:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800000a2:	6705                	lui	a4,0x1
    800000a4:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000aa:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000ae:	00001797          	auipc	a5,0x1
    800000b2:	e4278793          	addi	a5,a5,-446 # 80000ef0 <main>
    800000b6:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800000ba:	4781                	li	a5,0
    800000bc:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    800000c0:	67c1                	lui	a5,0x10
    800000c2:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    800000c4:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    800000c8:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000cc:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000d0:	2227e793          	ori	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000d4:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000d8:	57fd                	li	a5,-1
    800000da:	83a9                	srli	a5,a5,0xa
    800000dc:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000e0:	47bd                	li	a5,15
    800000e2:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000e6:	00000097          	auipc	ra,0x0
    800000ea:	f36080e7          	jalr	-202(ra) # 8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000ee:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000f2:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000f4:	823e                	mv	tp,a5
  asm volatile("mret");
    800000f6:	30200073          	mret
}
    800000fa:	60a2                	ld	ra,8(sp)
    800000fc:	6402                	ld	s0,0(sp)
    800000fe:	0141                	addi	sp,sp,16
    80000100:	8082                	ret

0000000080000102 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    80000102:	711d                	addi	sp,sp,-96
    80000104:	ec86                	sd	ra,88(sp)
    80000106:	e8a2                	sd	s0,80(sp)
    80000108:	e0ca                	sd	s2,64(sp)
    8000010a:	1080                	addi	s0,sp,96
  int i;

  for(i = 0; i < n; i++){
    8000010c:	04c05c63          	blez	a2,80000164 <consolewrite+0x62>
    80000110:	e4a6                	sd	s1,72(sp)
    80000112:	fc4e                	sd	s3,56(sp)
    80000114:	f852                	sd	s4,48(sp)
    80000116:	f456                	sd	s5,40(sp)
    80000118:	f05a                	sd	s6,32(sp)
    8000011a:	ec5e                	sd	s7,24(sp)
    8000011c:	8a2a                	mv	s4,a0
    8000011e:	84ae                	mv	s1,a1
    80000120:	89b2                	mv	s3,a2
    80000122:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    80000124:	faf40b93          	addi	s7,s0,-81
    80000128:	4b05                	li	s6,1
    8000012a:	5afd                	li	s5,-1
    8000012c:	86da                	mv	a3,s6
    8000012e:	8626                	mv	a2,s1
    80000130:	85d2                	mv	a1,s4
    80000132:	855e                	mv	a0,s7
    80000134:	00002097          	auipc	ra,0x2
    80000138:	436080e7          	jalr	1078(ra) # 8000256a <either_copyin>
    8000013c:	03550663          	beq	a0,s5,80000168 <consolewrite+0x66>
      break;
    uartputc(c);
    80000140:	faf44503          	lbu	a0,-81(s0)
    80000144:	00000097          	auipc	ra,0x0
    80000148:	7da080e7          	jalr	2010(ra) # 8000091e <uartputc>
  for(i = 0; i < n; i++){
    8000014c:	2905                	addiw	s2,s2,1
    8000014e:	0485                	addi	s1,s1,1
    80000150:	fd299ee3          	bne	s3,s2,8000012c <consolewrite+0x2a>
    80000154:	894e                	mv	s2,s3
    80000156:	64a6                	ld	s1,72(sp)
    80000158:	79e2                	ld	s3,56(sp)
    8000015a:	7a42                	ld	s4,48(sp)
    8000015c:	7aa2                	ld	s5,40(sp)
    8000015e:	7b02                	ld	s6,32(sp)
    80000160:	6be2                	ld	s7,24(sp)
    80000162:	a809                	j	80000174 <consolewrite+0x72>
    80000164:	4901                	li	s2,0
    80000166:	a039                	j	80000174 <consolewrite+0x72>
    80000168:	64a6                	ld	s1,72(sp)
    8000016a:	79e2                	ld	s3,56(sp)
    8000016c:	7a42                	ld	s4,48(sp)
    8000016e:	7aa2                	ld	s5,40(sp)
    80000170:	7b02                	ld	s6,32(sp)
    80000172:	6be2                	ld	s7,24(sp)
  }

  return i;
}
    80000174:	854a                	mv	a0,s2
    80000176:	60e6                	ld	ra,88(sp)
    80000178:	6446                	ld	s0,80(sp)
    8000017a:	6906                	ld	s2,64(sp)
    8000017c:	6125                	addi	sp,sp,96
    8000017e:	8082                	ret

0000000080000180 <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000180:	711d                	addi	sp,sp,-96
    80000182:	ec86                	sd	ra,88(sp)
    80000184:	e8a2                	sd	s0,80(sp)
    80000186:	e4a6                	sd	s1,72(sp)
    80000188:	e0ca                	sd	s2,64(sp)
    8000018a:	fc4e                	sd	s3,56(sp)
    8000018c:	f852                	sd	s4,48(sp)
    8000018e:	f456                	sd	s5,40(sp)
    80000190:	f05a                	sd	s6,32(sp)
    80000192:	1080                	addi	s0,sp,96
    80000194:	8aaa                	mv	s5,a0
    80000196:	8a2e                	mv	s4,a1
    80000198:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    8000019a:	8b32                	mv	s6,a2
  acquire(&cons.lock);
    8000019c:	00011517          	auipc	a0,0x11
    800001a0:	87450513          	addi	a0,a0,-1932 # 80010a10 <cons>
    800001a4:	00001097          	auipc	ra,0x1
    800001a8:	a9a080e7          	jalr	-1382(ra) # 80000c3e <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    800001ac:	00011497          	auipc	s1,0x11
    800001b0:	86448493          	addi	s1,s1,-1948 # 80010a10 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001b4:	00011917          	auipc	s2,0x11
    800001b8:	8f490913          	addi	s2,s2,-1804 # 80010aa8 <cons+0x98>
  while(n > 0){
    800001bc:	0d305563          	blez	s3,80000286 <consoleread+0x106>
    while(cons.r == cons.w){
    800001c0:	0984a783          	lw	a5,152(s1)
    800001c4:	09c4a703          	lw	a4,156(s1)
    800001c8:	0af71a63          	bne	a4,a5,8000027c <consoleread+0xfc>
      if(killed(myproc())){
    800001cc:	00002097          	auipc	ra,0x2
    800001d0:	89c080e7          	jalr	-1892(ra) # 80001a68 <myproc>
    800001d4:	00002097          	auipc	ra,0x2
    800001d8:	1e6080e7          	jalr	486(ra) # 800023ba <killed>
    800001dc:	e52d                	bnez	a0,80000246 <consoleread+0xc6>
      sleep(&cons.r, &cons.lock);
    800001de:	85a6                	mv	a1,s1
    800001e0:	854a                	mv	a0,s2
    800001e2:	00002097          	auipc	ra,0x2
    800001e6:	f30080e7          	jalr	-208(ra) # 80002112 <sleep>
    while(cons.r == cons.w){
    800001ea:	0984a783          	lw	a5,152(s1)
    800001ee:	09c4a703          	lw	a4,156(s1)
    800001f2:	fcf70de3          	beq	a4,a5,800001cc <consoleread+0x4c>
    800001f6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001f8:	00011717          	auipc	a4,0x11
    800001fc:	81870713          	addi	a4,a4,-2024 # 80010a10 <cons>
    80000200:	0017869b          	addiw	a3,a5,1
    80000204:	08d72c23          	sw	a3,152(a4)
    80000208:	07f7f693          	andi	a3,a5,127
    8000020c:	9736                	add	a4,a4,a3
    8000020e:	01874703          	lbu	a4,24(a4)
    80000212:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    80000216:	4691                	li	a3,4
    80000218:	04db8a63          	beq	s7,a3,8000026c <consoleread+0xec>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    8000021c:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000220:	4685                	li	a3,1
    80000222:	faf40613          	addi	a2,s0,-81
    80000226:	85d2                	mv	a1,s4
    80000228:	8556                	mv	a0,s5
    8000022a:	00002097          	auipc	ra,0x2
    8000022e:	2ea080e7          	jalr	746(ra) # 80002514 <either_copyout>
    80000232:	57fd                	li	a5,-1
    80000234:	04f50863          	beq	a0,a5,80000284 <consoleread+0x104>
      break;

    dst++;
    80000238:	0a05                	addi	s4,s4,1
    --n;
    8000023a:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    8000023c:	47a9                	li	a5,10
    8000023e:	04fb8f63          	beq	s7,a5,8000029c <consoleread+0x11c>
    80000242:	6be2                	ld	s7,24(sp)
    80000244:	bfa5                	j	800001bc <consoleread+0x3c>
        release(&cons.lock);
    80000246:	00010517          	auipc	a0,0x10
    8000024a:	7ca50513          	addi	a0,a0,1994 # 80010a10 <cons>
    8000024e:	00001097          	auipc	ra,0x1
    80000252:	aa0080e7          	jalr	-1376(ra) # 80000cee <release>
        return -1;
    80000256:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000258:	60e6                	ld	ra,88(sp)
    8000025a:	6446                	ld	s0,80(sp)
    8000025c:	64a6                	ld	s1,72(sp)
    8000025e:	6906                	ld	s2,64(sp)
    80000260:	79e2                	ld	s3,56(sp)
    80000262:	7a42                	ld	s4,48(sp)
    80000264:	7aa2                	ld	s5,40(sp)
    80000266:	7b02                	ld	s6,32(sp)
    80000268:	6125                	addi	sp,sp,96
    8000026a:	8082                	ret
      if(n < target){
    8000026c:	0169fa63          	bgeu	s3,s6,80000280 <consoleread+0x100>
        cons.r--;
    80000270:	00011717          	auipc	a4,0x11
    80000274:	82f72c23          	sw	a5,-1992(a4) # 80010aa8 <cons+0x98>
    80000278:	6be2                	ld	s7,24(sp)
    8000027a:	a031                	j	80000286 <consoleread+0x106>
    8000027c:	ec5e                	sd	s7,24(sp)
    8000027e:	bfad                	j	800001f8 <consoleread+0x78>
    80000280:	6be2                	ld	s7,24(sp)
    80000282:	a011                	j	80000286 <consoleread+0x106>
    80000284:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000286:	00010517          	auipc	a0,0x10
    8000028a:	78a50513          	addi	a0,a0,1930 # 80010a10 <cons>
    8000028e:	00001097          	auipc	ra,0x1
    80000292:	a60080e7          	jalr	-1440(ra) # 80000cee <release>
  return target - n;
    80000296:	413b053b          	subw	a0,s6,s3
    8000029a:	bf7d                	j	80000258 <consoleread+0xd8>
    8000029c:	6be2                	ld	s7,24(sp)
    8000029e:	b7e5                	j	80000286 <consoleread+0x106>

00000000800002a0 <consputc>:
{
    800002a0:	1141                	addi	sp,sp,-16
    800002a2:	e406                	sd	ra,8(sp)
    800002a4:	e022                	sd	s0,0(sp)
    800002a6:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    800002a8:	10000793          	li	a5,256
    800002ac:	00f50a63          	beq	a0,a5,800002c0 <consputc+0x20>
    uartputc_sync(c);
    800002b0:	00000097          	auipc	ra,0x0
    800002b4:	590080e7          	jalr	1424(ra) # 80000840 <uartputc_sync>
}
    800002b8:	60a2                	ld	ra,8(sp)
    800002ba:	6402                	ld	s0,0(sp)
    800002bc:	0141                	addi	sp,sp,16
    800002be:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    800002c0:	4521                	li	a0,8
    800002c2:	00000097          	auipc	ra,0x0
    800002c6:	57e080e7          	jalr	1406(ra) # 80000840 <uartputc_sync>
    800002ca:	02000513          	li	a0,32
    800002ce:	00000097          	auipc	ra,0x0
    800002d2:	572080e7          	jalr	1394(ra) # 80000840 <uartputc_sync>
    800002d6:	4521                	li	a0,8
    800002d8:	00000097          	auipc	ra,0x0
    800002dc:	568080e7          	jalr	1384(ra) # 80000840 <uartputc_sync>
    800002e0:	bfe1                	j	800002b8 <consputc+0x18>

00000000800002e2 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002e2:	7179                	addi	sp,sp,-48
    800002e4:	f406                	sd	ra,40(sp)
    800002e6:	f022                	sd	s0,32(sp)
    800002e8:	ec26                	sd	s1,24(sp)
    800002ea:	1800                	addi	s0,sp,48
    800002ec:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002ee:	00010517          	auipc	a0,0x10
    800002f2:	72250513          	addi	a0,a0,1826 # 80010a10 <cons>
    800002f6:	00001097          	auipc	ra,0x1
    800002fa:	948080e7          	jalr	-1720(ra) # 80000c3e <acquire>

  switch(c){
    800002fe:	47d5                	li	a5,21
    80000300:	0af48463          	beq	s1,a5,800003a8 <consoleintr+0xc6>
    80000304:	0297c963          	blt	a5,s1,80000336 <consoleintr+0x54>
    80000308:	47a1                	li	a5,8
    8000030a:	10f48063          	beq	s1,a5,8000040a <consoleintr+0x128>
    8000030e:	47c1                	li	a5,16
    80000310:	12f49363          	bne	s1,a5,80000436 <consoleintr+0x154>
  case C('P'):  // Print process list.
    procdump();
    80000314:	00002097          	auipc	ra,0x2
    80000318:	2ac080e7          	jalr	684(ra) # 800025c0 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    8000031c:	00010517          	auipc	a0,0x10
    80000320:	6f450513          	addi	a0,a0,1780 # 80010a10 <cons>
    80000324:	00001097          	auipc	ra,0x1
    80000328:	9ca080e7          	jalr	-1590(ra) # 80000cee <release>
}
    8000032c:	70a2                	ld	ra,40(sp)
    8000032e:	7402                	ld	s0,32(sp)
    80000330:	64e2                	ld	s1,24(sp)
    80000332:	6145                	addi	sp,sp,48
    80000334:	8082                	ret
  switch(c){
    80000336:	07f00793          	li	a5,127
    8000033a:	0cf48863          	beq	s1,a5,8000040a <consoleintr+0x128>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    8000033e:	00010717          	auipc	a4,0x10
    80000342:	6d270713          	addi	a4,a4,1746 # 80010a10 <cons>
    80000346:	0a072783          	lw	a5,160(a4)
    8000034a:	09872703          	lw	a4,152(a4)
    8000034e:	9f99                	subw	a5,a5,a4
    80000350:	07f00713          	li	a4,127
    80000354:	fcf764e3          	bltu	a4,a5,8000031c <consoleintr+0x3a>
      c = (c == '\r') ? '\n' : c;
    80000358:	47b5                	li	a5,13
    8000035a:	0ef48163          	beq	s1,a5,8000043c <consoleintr+0x15a>
      consputc(c);
    8000035e:	8526                	mv	a0,s1
    80000360:	00000097          	auipc	ra,0x0
    80000364:	f40080e7          	jalr	-192(ra) # 800002a0 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000368:	00010797          	auipc	a5,0x10
    8000036c:	6a878793          	addi	a5,a5,1704 # 80010a10 <cons>
    80000370:	0a07a683          	lw	a3,160(a5)
    80000374:	0016871b          	addiw	a4,a3,1
    80000378:	863a                	mv	a2,a4
    8000037a:	0ae7a023          	sw	a4,160(a5)
    8000037e:	07f6f693          	andi	a3,a3,127
    80000382:	97b6                	add	a5,a5,a3
    80000384:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000388:	47a9                	li	a5,10
    8000038a:	0cf48f63          	beq	s1,a5,80000468 <consoleintr+0x186>
    8000038e:	4791                	li	a5,4
    80000390:	0cf48c63          	beq	s1,a5,80000468 <consoleintr+0x186>
    80000394:	00010797          	auipc	a5,0x10
    80000398:	7147a783          	lw	a5,1812(a5) # 80010aa8 <cons+0x98>
    8000039c:	9f1d                	subw	a4,a4,a5
    8000039e:	08000793          	li	a5,128
    800003a2:	f6f71de3          	bne	a4,a5,8000031c <consoleintr+0x3a>
    800003a6:	a0c9                	j	80000468 <consoleintr+0x186>
    800003a8:	e84a                	sd	s2,16(sp)
    800003aa:	e44e                	sd	s3,8(sp)
    while(cons.e != cons.w &&
    800003ac:	00010717          	auipc	a4,0x10
    800003b0:	66470713          	addi	a4,a4,1636 # 80010a10 <cons>
    800003b4:	0a072783          	lw	a5,160(a4)
    800003b8:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800003bc:	00010497          	auipc	s1,0x10
    800003c0:	65448493          	addi	s1,s1,1620 # 80010a10 <cons>
    while(cons.e != cons.w &&
    800003c4:	4929                	li	s2,10
      consputc(BACKSPACE);
    800003c6:	10000993          	li	s3,256
    while(cons.e != cons.w &&
    800003ca:	02f70a63          	beq	a4,a5,800003fe <consoleintr+0x11c>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800003ce:	37fd                	addiw	a5,a5,-1
    800003d0:	07f7f713          	andi	a4,a5,127
    800003d4:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    800003d6:	01874703          	lbu	a4,24(a4)
    800003da:	03270563          	beq	a4,s2,80000404 <consoleintr+0x122>
      cons.e--;
    800003de:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003e2:	854e                	mv	a0,s3
    800003e4:	00000097          	auipc	ra,0x0
    800003e8:	ebc080e7          	jalr	-324(ra) # 800002a0 <consputc>
    while(cons.e != cons.w &&
    800003ec:	0a04a783          	lw	a5,160(s1)
    800003f0:	09c4a703          	lw	a4,156(s1)
    800003f4:	fcf71de3          	bne	a4,a5,800003ce <consoleintr+0xec>
    800003f8:	6942                	ld	s2,16(sp)
    800003fa:	69a2                	ld	s3,8(sp)
    800003fc:	b705                	j	8000031c <consoleintr+0x3a>
    800003fe:	6942                	ld	s2,16(sp)
    80000400:	69a2                	ld	s3,8(sp)
    80000402:	bf29                	j	8000031c <consoleintr+0x3a>
    80000404:	6942                	ld	s2,16(sp)
    80000406:	69a2                	ld	s3,8(sp)
    80000408:	bf11                	j	8000031c <consoleintr+0x3a>
    if(cons.e != cons.w){
    8000040a:	00010717          	auipc	a4,0x10
    8000040e:	60670713          	addi	a4,a4,1542 # 80010a10 <cons>
    80000412:	0a072783          	lw	a5,160(a4)
    80000416:	09c72703          	lw	a4,156(a4)
    8000041a:	f0f701e3          	beq	a4,a5,8000031c <consoleintr+0x3a>
      cons.e--;
    8000041e:	37fd                	addiw	a5,a5,-1
    80000420:	00010717          	auipc	a4,0x10
    80000424:	68f72823          	sw	a5,1680(a4) # 80010ab0 <cons+0xa0>
      consputc(BACKSPACE);
    80000428:	10000513          	li	a0,256
    8000042c:	00000097          	auipc	ra,0x0
    80000430:	e74080e7          	jalr	-396(ra) # 800002a0 <consputc>
    80000434:	b5e5                	j	8000031c <consoleintr+0x3a>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000436:	ee0483e3          	beqz	s1,8000031c <consoleintr+0x3a>
    8000043a:	b711                	j	8000033e <consoleintr+0x5c>
      consputc(c);
    8000043c:	4529                	li	a0,10
    8000043e:	00000097          	auipc	ra,0x0
    80000442:	e62080e7          	jalr	-414(ra) # 800002a0 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000446:	00010797          	auipc	a5,0x10
    8000044a:	5ca78793          	addi	a5,a5,1482 # 80010a10 <cons>
    8000044e:	0a07a703          	lw	a4,160(a5)
    80000452:	0017069b          	addiw	a3,a4,1
    80000456:	8636                	mv	a2,a3
    80000458:	0ad7a023          	sw	a3,160(a5)
    8000045c:	07f77713          	andi	a4,a4,127
    80000460:	97ba                	add	a5,a5,a4
    80000462:	4729                	li	a4,10
    80000464:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80000468:	00010797          	auipc	a5,0x10
    8000046c:	64c7a223          	sw	a2,1604(a5) # 80010aac <cons+0x9c>
        wakeup(&cons.r);
    80000470:	00010517          	auipc	a0,0x10
    80000474:	63850513          	addi	a0,a0,1592 # 80010aa8 <cons+0x98>
    80000478:	00002097          	auipc	ra,0x2
    8000047c:	cfe080e7          	jalr	-770(ra) # 80002176 <wakeup>
    80000480:	bd71                	j	8000031c <consoleintr+0x3a>

0000000080000482 <consoleinit>:

void
consoleinit(void)
{
    80000482:	1141                	addi	sp,sp,-16
    80000484:	e406                	sd	ra,8(sp)
    80000486:	e022                	sd	s0,0(sp)
    80000488:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000048a:	00008597          	auipc	a1,0x8
    8000048e:	b7658593          	addi	a1,a1,-1162 # 80008000 <etext>
    80000492:	00010517          	auipc	a0,0x10
    80000496:	57e50513          	addi	a0,a0,1406 # 80010a10 <cons>
    8000049a:	00000097          	auipc	ra,0x0
    8000049e:	710080e7          	jalr	1808(ra) # 80000baa <initlock>

  uartinit();
    800004a2:	00000097          	auipc	ra,0x0
    800004a6:	344080e7          	jalr	836(ra) # 800007e6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    800004aa:	00020797          	auipc	a5,0x20
    800004ae:	6fe78793          	addi	a5,a5,1790 # 80020ba8 <devsw>
    800004b2:	00000717          	auipc	a4,0x0
    800004b6:	cce70713          	addi	a4,a4,-818 # 80000180 <consoleread>
    800004ba:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800004bc:	00000717          	auipc	a4,0x0
    800004c0:	c4670713          	addi	a4,a4,-954 # 80000102 <consolewrite>
    800004c4:	ef98                	sd	a4,24(a5)
}
    800004c6:	60a2                	ld	ra,8(sp)
    800004c8:	6402                	ld	s0,0(sp)
    800004ca:	0141                	addi	sp,sp,16
    800004cc:	8082                	ret

00000000800004ce <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(int xx, int base, int sign)
{
    800004ce:	7179                	addi	sp,sp,-48
    800004d0:	f406                	sd	ra,40(sp)
    800004d2:	f022                	sd	s0,32(sp)
    800004d4:	ec26                	sd	s1,24(sp)
    800004d6:	e84a                	sd	s2,16(sp)
    800004d8:	1800                	addi	s0,sp,48
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
    800004da:	c219                	beqz	a2,800004e0 <printint+0x12>
    800004dc:	06054e63          	bltz	a0,80000558 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    800004e0:	4e01                	li	t3,0

  i = 0;
    800004e2:	fd040313          	addi	t1,s0,-48
    x = xx;
    800004e6:	869a                	mv	a3,t1
  i = 0;
    800004e8:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    800004ea:	00008817          	auipc	a6,0x8
    800004ee:	23e80813          	addi	a6,a6,574 # 80008728 <digits>
    800004f2:	88be                	mv	a7,a5
    800004f4:	0017861b          	addiw	a2,a5,1
    800004f8:	87b2                	mv	a5,a2
    800004fa:	02b5773b          	remuw	a4,a0,a1
    800004fe:	1702                	slli	a4,a4,0x20
    80000500:	9301                	srli	a4,a4,0x20
    80000502:	9742                	add	a4,a4,a6
    80000504:	00074703          	lbu	a4,0(a4)
    80000508:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    8000050c:	872a                	mv	a4,a0
    8000050e:	02b5553b          	divuw	a0,a0,a1
    80000512:	0685                	addi	a3,a3,1
    80000514:	fcb77fe3          	bgeu	a4,a1,800004f2 <printint+0x24>

  if(sign)
    80000518:	000e0c63          	beqz	t3,80000530 <printint+0x62>
    buf[i++] = '-';
    8000051c:	fe060793          	addi	a5,a2,-32
    80000520:	00878633          	add	a2,a5,s0
    80000524:	02d00793          	li	a5,45
    80000528:	fef60823          	sb	a5,-16(a2)
    8000052c:	0028879b          	addiw	a5,a7,2

  while(--i >= 0)
    80000530:	fff7891b          	addiw	s2,a5,-1
    80000534:	006784b3          	add	s1,a5,t1
    consputc(buf[i]);
    80000538:	fff4c503          	lbu	a0,-1(s1)
    8000053c:	00000097          	auipc	ra,0x0
    80000540:	d64080e7          	jalr	-668(ra) # 800002a0 <consputc>
  while(--i >= 0)
    80000544:	397d                	addiw	s2,s2,-1
    80000546:	14fd                	addi	s1,s1,-1
    80000548:	fe0958e3          	bgez	s2,80000538 <printint+0x6a>
}
    8000054c:	70a2                	ld	ra,40(sp)
    8000054e:	7402                	ld	s0,32(sp)
    80000550:	64e2                	ld	s1,24(sp)
    80000552:	6942                	ld	s2,16(sp)
    80000554:	6145                	addi	sp,sp,48
    80000556:	8082                	ret
    x = -xx;
    80000558:	40a0053b          	negw	a0,a0
  if(sign && (sign = xx < 0))
    8000055c:	4e05                	li	t3,1
    x = -xx;
    8000055e:	b751                	j	800004e2 <printint+0x14>

0000000080000560 <panic>:
    release(&pr.lock);
}

void
panic(char *s)
{
    80000560:	1101                	addi	sp,sp,-32
    80000562:	ec06                	sd	ra,24(sp)
    80000564:	e822                	sd	s0,16(sp)
    80000566:	e426                	sd	s1,8(sp)
    80000568:	1000                	addi	s0,sp,32
    8000056a:	84aa                	mv	s1,a0
  pr.locking = 0;
    8000056c:	00010797          	auipc	a5,0x10
    80000570:	5607a223          	sw	zero,1380(a5) # 80010ad0 <pr+0x18>
  printf("panic: ");
    80000574:	00008517          	auipc	a0,0x8
    80000578:	a9450513          	addi	a0,a0,-1388 # 80008008 <etext+0x8>
    8000057c:	00000097          	auipc	ra,0x0
    80000580:	02e080e7          	jalr	46(ra) # 800005aa <printf>
  printf(s);
    80000584:	8526                	mv	a0,s1
    80000586:	00000097          	auipc	ra,0x0
    8000058a:	024080e7          	jalr	36(ra) # 800005aa <printf>
  printf("\n");
    8000058e:	00008517          	auipc	a0,0x8
    80000592:	a8250513          	addi	a0,a0,-1406 # 80008010 <etext+0x10>
    80000596:	00000097          	auipc	ra,0x0
    8000059a:	014080e7          	jalr	20(ra) # 800005aa <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000059e:	4785                	li	a5,1
    800005a0:	00008717          	auipc	a4,0x8
    800005a4:	2ef72823          	sw	a5,752(a4) # 80008890 <panicked>
  for(;;)
    800005a8:	a001                	j	800005a8 <panic+0x48>

00000000800005aa <printf>:
{
    800005aa:	7131                	addi	sp,sp,-192
    800005ac:	fc86                	sd	ra,120(sp)
    800005ae:	f8a2                	sd	s0,112(sp)
    800005b0:	e8d2                	sd	s4,80(sp)
    800005b2:	ec6e                	sd	s11,24(sp)
    800005b4:	0100                	addi	s0,sp,128
    800005b6:	8a2a                	mv	s4,a0
    800005b8:	e40c                	sd	a1,8(s0)
    800005ba:	e810                	sd	a2,16(s0)
    800005bc:	ec14                	sd	a3,24(s0)
    800005be:	f018                	sd	a4,32(s0)
    800005c0:	f41c                	sd	a5,40(s0)
    800005c2:	03043823          	sd	a6,48(s0)
    800005c6:	03143c23          	sd	a7,56(s0)
  locking = pr.locking;
    800005ca:	00010d97          	auipc	s11,0x10
    800005ce:	506dad83          	lw	s11,1286(s11) # 80010ad0 <pr+0x18>
  if(locking)
    800005d2:	040d9463          	bnez	s11,8000061a <printf+0x70>
  if (fmt == 0)
    800005d6:	040a0b63          	beqz	s4,8000062c <printf+0x82>
  va_start(ap, fmt);
    800005da:	00840793          	addi	a5,s0,8
    800005de:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    800005e2:	000a4503          	lbu	a0,0(s4)
    800005e6:	18050c63          	beqz	a0,8000077e <printf+0x1d4>
    800005ea:	f4a6                	sd	s1,104(sp)
    800005ec:	f0ca                	sd	s2,96(sp)
    800005ee:	ecce                	sd	s3,88(sp)
    800005f0:	e4d6                	sd	s5,72(sp)
    800005f2:	e0da                	sd	s6,64(sp)
    800005f4:	fc5e                	sd	s7,56(sp)
    800005f6:	f862                	sd	s8,48(sp)
    800005f8:	f466                	sd	s9,40(sp)
    800005fa:	f06a                	sd	s10,32(sp)
    800005fc:	4981                	li	s3,0
    if(c != '%'){
    800005fe:	02500b13          	li	s6,37
    switch(c){
    80000602:	07000b93          	li	s7,112
  consputc('x');
    80000606:	07800c93          	li	s9,120
    8000060a:	4d41                	li	s10,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    8000060c:	00008a97          	auipc	s5,0x8
    80000610:	11ca8a93          	addi	s5,s5,284 # 80008728 <digits>
    switch(c){
    80000614:	07300c13          	li	s8,115
    80000618:	a0b9                	j	80000666 <printf+0xbc>
    acquire(&pr.lock);
    8000061a:	00010517          	auipc	a0,0x10
    8000061e:	49e50513          	addi	a0,a0,1182 # 80010ab8 <pr>
    80000622:	00000097          	auipc	ra,0x0
    80000626:	61c080e7          	jalr	1564(ra) # 80000c3e <acquire>
    8000062a:	b775                	j	800005d6 <printf+0x2c>
    8000062c:	f4a6                	sd	s1,104(sp)
    8000062e:	f0ca                	sd	s2,96(sp)
    80000630:	ecce                	sd	s3,88(sp)
    80000632:	e4d6                	sd	s5,72(sp)
    80000634:	e0da                	sd	s6,64(sp)
    80000636:	fc5e                	sd	s7,56(sp)
    80000638:	f862                	sd	s8,48(sp)
    8000063a:	f466                	sd	s9,40(sp)
    8000063c:	f06a                	sd	s10,32(sp)
    panic("null fmt");
    8000063e:	00008517          	auipc	a0,0x8
    80000642:	9e250513          	addi	a0,a0,-1566 # 80008020 <etext+0x20>
    80000646:	00000097          	auipc	ra,0x0
    8000064a:	f1a080e7          	jalr	-230(ra) # 80000560 <panic>
      consputc(c);
    8000064e:	00000097          	auipc	ra,0x0
    80000652:	c52080e7          	jalr	-942(ra) # 800002a0 <consputc>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    80000656:	0019879b          	addiw	a5,s3,1
    8000065a:	89be                	mv	s3,a5
    8000065c:	97d2                	add	a5,a5,s4
    8000065e:	0007c503          	lbu	a0,0(a5)
    80000662:	10050563          	beqz	a0,8000076c <printf+0x1c2>
    if(c != '%'){
    80000666:	ff6514e3          	bne	a0,s6,8000064e <printf+0xa4>
    c = fmt[++i] & 0xff;
    8000066a:	0019879b          	addiw	a5,s3,1
    8000066e:	89be                	mv	s3,a5
    80000670:	97d2                	add	a5,a5,s4
    80000672:	0007c783          	lbu	a5,0(a5)
    80000676:	0007849b          	sext.w	s1,a5
    if(c == 0)
    8000067a:	10078a63          	beqz	a5,8000078e <printf+0x1e4>
    switch(c){
    8000067e:	05778a63          	beq	a5,s7,800006d2 <printf+0x128>
    80000682:	02fbf463          	bgeu	s7,a5,800006aa <printf+0x100>
    80000686:	09878763          	beq	a5,s8,80000714 <printf+0x16a>
    8000068a:	0d979663          	bne	a5,s9,80000756 <printf+0x1ac>
      printint(va_arg(ap, int), 16, 1);
    8000068e:	f8843783          	ld	a5,-120(s0)
    80000692:	00878713          	addi	a4,a5,8
    80000696:	f8e43423          	sd	a4,-120(s0)
    8000069a:	4605                	li	a2,1
    8000069c:	85ea                	mv	a1,s10
    8000069e:	4388                	lw	a0,0(a5)
    800006a0:	00000097          	auipc	ra,0x0
    800006a4:	e2e080e7          	jalr	-466(ra) # 800004ce <printint>
      break;
    800006a8:	b77d                	j	80000656 <printf+0xac>
    switch(c){
    800006aa:	0b678063          	beq	a5,s6,8000074a <printf+0x1a0>
    800006ae:	06400713          	li	a4,100
    800006b2:	0ae79263          	bne	a5,a4,80000756 <printf+0x1ac>
      printint(va_arg(ap, int), 10, 1);
    800006b6:	f8843783          	ld	a5,-120(s0)
    800006ba:	00878713          	addi	a4,a5,8
    800006be:	f8e43423          	sd	a4,-120(s0)
    800006c2:	4605                	li	a2,1
    800006c4:	45a9                	li	a1,10
    800006c6:	4388                	lw	a0,0(a5)
    800006c8:	00000097          	auipc	ra,0x0
    800006cc:	e06080e7          	jalr	-506(ra) # 800004ce <printint>
      break;
    800006d0:	b759                	j	80000656 <printf+0xac>
      printptr(va_arg(ap, uint64));
    800006d2:	f8843783          	ld	a5,-120(s0)
    800006d6:	00878713          	addi	a4,a5,8
    800006da:	f8e43423          	sd	a4,-120(s0)
    800006de:	0007b903          	ld	s2,0(a5)
  consputc('0');
    800006e2:	03000513          	li	a0,48
    800006e6:	00000097          	auipc	ra,0x0
    800006ea:	bba080e7          	jalr	-1094(ra) # 800002a0 <consputc>
  consputc('x');
    800006ee:	8566                	mv	a0,s9
    800006f0:	00000097          	auipc	ra,0x0
    800006f4:	bb0080e7          	jalr	-1104(ra) # 800002a0 <consputc>
    800006f8:	84ea                	mv	s1,s10
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006fa:	03c95793          	srli	a5,s2,0x3c
    800006fe:	97d6                	add	a5,a5,s5
    80000700:	0007c503          	lbu	a0,0(a5)
    80000704:	00000097          	auipc	ra,0x0
    80000708:	b9c080e7          	jalr	-1124(ra) # 800002a0 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000070c:	0912                	slli	s2,s2,0x4
    8000070e:	34fd                	addiw	s1,s1,-1
    80000710:	f4ed                	bnez	s1,800006fa <printf+0x150>
    80000712:	b791                	j	80000656 <printf+0xac>
      if((s = va_arg(ap, char*)) == 0)
    80000714:	f8843783          	ld	a5,-120(s0)
    80000718:	00878713          	addi	a4,a5,8
    8000071c:	f8e43423          	sd	a4,-120(s0)
    80000720:	6384                	ld	s1,0(a5)
    80000722:	cc89                	beqz	s1,8000073c <printf+0x192>
      for(; *s; s++)
    80000724:	0004c503          	lbu	a0,0(s1)
    80000728:	d51d                	beqz	a0,80000656 <printf+0xac>
        consputc(*s);
    8000072a:	00000097          	auipc	ra,0x0
    8000072e:	b76080e7          	jalr	-1162(ra) # 800002a0 <consputc>
      for(; *s; s++)
    80000732:	0485                	addi	s1,s1,1
    80000734:	0004c503          	lbu	a0,0(s1)
    80000738:	f96d                	bnez	a0,8000072a <printf+0x180>
    8000073a:	bf31                	j	80000656 <printf+0xac>
        s = "(null)";
    8000073c:	00008497          	auipc	s1,0x8
    80000740:	8dc48493          	addi	s1,s1,-1828 # 80008018 <etext+0x18>
      for(; *s; s++)
    80000744:	02800513          	li	a0,40
    80000748:	b7cd                	j	8000072a <printf+0x180>
      consputc('%');
    8000074a:	855a                	mv	a0,s6
    8000074c:	00000097          	auipc	ra,0x0
    80000750:	b54080e7          	jalr	-1196(ra) # 800002a0 <consputc>
      break;
    80000754:	b709                	j	80000656 <printf+0xac>
      consputc('%');
    80000756:	855a                	mv	a0,s6
    80000758:	00000097          	auipc	ra,0x0
    8000075c:	b48080e7          	jalr	-1208(ra) # 800002a0 <consputc>
      consputc(c);
    80000760:	8526                	mv	a0,s1
    80000762:	00000097          	auipc	ra,0x0
    80000766:	b3e080e7          	jalr	-1218(ra) # 800002a0 <consputc>
      break;
    8000076a:	b5f5                	j	80000656 <printf+0xac>
    8000076c:	74a6                	ld	s1,104(sp)
    8000076e:	7906                	ld	s2,96(sp)
    80000770:	69e6                	ld	s3,88(sp)
    80000772:	6aa6                	ld	s5,72(sp)
    80000774:	6b06                	ld	s6,64(sp)
    80000776:	7be2                	ld	s7,56(sp)
    80000778:	7c42                	ld	s8,48(sp)
    8000077a:	7ca2                	ld	s9,40(sp)
    8000077c:	7d02                	ld	s10,32(sp)
  if(locking)
    8000077e:	020d9263          	bnez	s11,800007a2 <printf+0x1f8>
}
    80000782:	70e6                	ld	ra,120(sp)
    80000784:	7446                	ld	s0,112(sp)
    80000786:	6a46                	ld	s4,80(sp)
    80000788:	6de2                	ld	s11,24(sp)
    8000078a:	6129                	addi	sp,sp,192
    8000078c:	8082                	ret
    8000078e:	74a6                	ld	s1,104(sp)
    80000790:	7906                	ld	s2,96(sp)
    80000792:	69e6                	ld	s3,88(sp)
    80000794:	6aa6                	ld	s5,72(sp)
    80000796:	6b06                	ld	s6,64(sp)
    80000798:	7be2                	ld	s7,56(sp)
    8000079a:	7c42                	ld	s8,48(sp)
    8000079c:	7ca2                	ld	s9,40(sp)
    8000079e:	7d02                	ld	s10,32(sp)
    800007a0:	bff9                	j	8000077e <printf+0x1d4>
    release(&pr.lock);
    800007a2:	00010517          	auipc	a0,0x10
    800007a6:	31650513          	addi	a0,a0,790 # 80010ab8 <pr>
    800007aa:	00000097          	auipc	ra,0x0
    800007ae:	544080e7          	jalr	1348(ra) # 80000cee <release>
}
    800007b2:	bfc1                	j	80000782 <printf+0x1d8>

00000000800007b4 <printfinit>:
    ;
}

void
printfinit(void)
{
    800007b4:	1101                	addi	sp,sp,-32
    800007b6:	ec06                	sd	ra,24(sp)
    800007b8:	e822                	sd	s0,16(sp)
    800007ba:	e426                	sd	s1,8(sp)
    800007bc:	1000                	addi	s0,sp,32
  initlock(&pr.lock, "pr");
    800007be:	00010497          	auipc	s1,0x10
    800007c2:	2fa48493          	addi	s1,s1,762 # 80010ab8 <pr>
    800007c6:	00008597          	auipc	a1,0x8
    800007ca:	86a58593          	addi	a1,a1,-1942 # 80008030 <etext+0x30>
    800007ce:	8526                	mv	a0,s1
    800007d0:	00000097          	auipc	ra,0x0
    800007d4:	3da080e7          	jalr	986(ra) # 80000baa <initlock>
  pr.locking = 1;
    800007d8:	4785                	li	a5,1
    800007da:	cc9c                	sw	a5,24(s1)
}
    800007dc:	60e2                	ld	ra,24(sp)
    800007de:	6442                	ld	s0,16(sp)
    800007e0:	64a2                	ld	s1,8(sp)
    800007e2:	6105                	addi	sp,sp,32
    800007e4:	8082                	ret

00000000800007e6 <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007e6:	1141                	addi	sp,sp,-16
    800007e8:	e406                	sd	ra,8(sp)
    800007ea:	e022                	sd	s0,0(sp)
    800007ec:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007ee:	100007b7          	lui	a5,0x10000
    800007f2:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007f6:	10000737          	lui	a4,0x10000
    800007fa:	f8000693          	li	a3,-128
    800007fe:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80000802:	468d                	li	a3,3
    80000804:	10000637          	lui	a2,0x10000
    80000808:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    8000080c:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    80000810:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    80000814:	8732                	mv	a4,a2
    80000816:	461d                	li	a2,7
    80000818:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    8000081c:	00d780a3          	sb	a3,1(a5)

  initlock(&uart_tx_lock, "uart");
    80000820:	00008597          	auipc	a1,0x8
    80000824:	81858593          	addi	a1,a1,-2024 # 80008038 <etext+0x38>
    80000828:	00010517          	auipc	a0,0x10
    8000082c:	2b050513          	addi	a0,a0,688 # 80010ad8 <uart_tx_lock>
    80000830:	00000097          	auipc	ra,0x0
    80000834:	37a080e7          	jalr	890(ra) # 80000baa <initlock>
}
    80000838:	60a2                	ld	ra,8(sp)
    8000083a:	6402                	ld	s0,0(sp)
    8000083c:	0141                	addi	sp,sp,16
    8000083e:	8082                	ret

0000000080000840 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000840:	1101                	addi	sp,sp,-32
    80000842:	ec06                	sd	ra,24(sp)
    80000844:	e822                	sd	s0,16(sp)
    80000846:	e426                	sd	s1,8(sp)
    80000848:	1000                	addi	s0,sp,32
    8000084a:	84aa                	mv	s1,a0
  push_off();
    8000084c:	00000097          	auipc	ra,0x0
    80000850:	3a6080e7          	jalr	934(ra) # 80000bf2 <push_off>

  if(panicked){
    80000854:	00008797          	auipc	a5,0x8
    80000858:	03c7a783          	lw	a5,60(a5) # 80008890 <panicked>
    8000085c:	eb85                	bnez	a5,8000088c <uartputc_sync+0x4c>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000085e:	10000737          	lui	a4,0x10000
    80000862:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000864:	00074783          	lbu	a5,0(a4)
    80000868:	0207f793          	andi	a5,a5,32
    8000086c:	dfe5                	beqz	a5,80000864 <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    8000086e:	0ff4f513          	zext.b	a0,s1
    80000872:	100007b7          	lui	a5,0x10000
    80000876:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    8000087a:	00000097          	auipc	ra,0x0
    8000087e:	418080e7          	jalr	1048(ra) # 80000c92 <pop_off>
}
    80000882:	60e2                	ld	ra,24(sp)
    80000884:	6442                	ld	s0,16(sp)
    80000886:	64a2                	ld	s1,8(sp)
    80000888:	6105                	addi	sp,sp,32
    8000088a:	8082                	ret
    for(;;)
    8000088c:	a001                	j	8000088c <uartputc_sync+0x4c>

000000008000088e <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    8000088e:	00008797          	auipc	a5,0x8
    80000892:	00a7b783          	ld	a5,10(a5) # 80008898 <uart_tx_r>
    80000896:	00008717          	auipc	a4,0x8
    8000089a:	00a73703          	ld	a4,10(a4) # 800088a0 <uart_tx_w>
    8000089e:	06f70f63          	beq	a4,a5,8000091c <uartstart+0x8e>
{
    800008a2:	7139                	addi	sp,sp,-64
    800008a4:	fc06                	sd	ra,56(sp)
    800008a6:	f822                	sd	s0,48(sp)
    800008a8:	f426                	sd	s1,40(sp)
    800008aa:	f04a                	sd	s2,32(sp)
    800008ac:	ec4e                	sd	s3,24(sp)
    800008ae:	e852                	sd	s4,16(sp)
    800008b0:	e456                	sd	s5,8(sp)
    800008b2:	e05a                	sd	s6,0(sp)
    800008b4:	0080                	addi	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008b6:	10000937          	lui	s2,0x10000
    800008ba:	0915                	addi	s2,s2,5 # 10000005 <_entry-0x6ffffffb>
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008bc:	00010a97          	auipc	s5,0x10
    800008c0:	21ca8a93          	addi	s5,s5,540 # 80010ad8 <uart_tx_lock>
    uart_tx_r += 1;
    800008c4:	00008497          	auipc	s1,0x8
    800008c8:	fd448493          	addi	s1,s1,-44 # 80008898 <uart_tx_r>
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    
    WriteReg(THR, c);
    800008cc:	10000a37          	lui	s4,0x10000
    if(uart_tx_w == uart_tx_r){
    800008d0:	00008997          	auipc	s3,0x8
    800008d4:	fd098993          	addi	s3,s3,-48 # 800088a0 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008d8:	00094703          	lbu	a4,0(s2)
    800008dc:	02077713          	andi	a4,a4,32
    800008e0:	c705                	beqz	a4,80000908 <uartstart+0x7a>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008e2:	01f7f713          	andi	a4,a5,31
    800008e6:	9756                	add	a4,a4,s5
    800008e8:	01874b03          	lbu	s6,24(a4)
    uart_tx_r += 1;
    800008ec:	0785                	addi	a5,a5,1
    800008ee:	e09c                	sd	a5,0(s1)
    wakeup(&uart_tx_r);
    800008f0:	8526                	mv	a0,s1
    800008f2:	00002097          	auipc	ra,0x2
    800008f6:	884080e7          	jalr	-1916(ra) # 80002176 <wakeup>
    WriteReg(THR, c);
    800008fa:	016a0023          	sb	s6,0(s4) # 10000000 <_entry-0x70000000>
    if(uart_tx_w == uart_tx_r){
    800008fe:	609c                	ld	a5,0(s1)
    80000900:	0009b703          	ld	a4,0(s3)
    80000904:	fcf71ae3          	bne	a4,a5,800008d8 <uartstart+0x4a>
  }
}
    80000908:	70e2                	ld	ra,56(sp)
    8000090a:	7442                	ld	s0,48(sp)
    8000090c:	74a2                	ld	s1,40(sp)
    8000090e:	7902                	ld	s2,32(sp)
    80000910:	69e2                	ld	s3,24(sp)
    80000912:	6a42                	ld	s4,16(sp)
    80000914:	6aa2                	ld	s5,8(sp)
    80000916:	6b02                	ld	s6,0(sp)
    80000918:	6121                	addi	sp,sp,64
    8000091a:	8082                	ret
    8000091c:	8082                	ret

000000008000091e <uartputc>:
{
    8000091e:	7179                	addi	sp,sp,-48
    80000920:	f406                	sd	ra,40(sp)
    80000922:	f022                	sd	s0,32(sp)
    80000924:	ec26                	sd	s1,24(sp)
    80000926:	e84a                	sd	s2,16(sp)
    80000928:	e44e                	sd	s3,8(sp)
    8000092a:	e052                	sd	s4,0(sp)
    8000092c:	1800                	addi	s0,sp,48
    8000092e:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    80000930:	00010517          	auipc	a0,0x10
    80000934:	1a850513          	addi	a0,a0,424 # 80010ad8 <uart_tx_lock>
    80000938:	00000097          	auipc	ra,0x0
    8000093c:	306080e7          	jalr	774(ra) # 80000c3e <acquire>
  if(panicked){
    80000940:	00008797          	auipc	a5,0x8
    80000944:	f507a783          	lw	a5,-176(a5) # 80008890 <panicked>
    80000948:	e7c9                	bnez	a5,800009d2 <uartputc+0xb4>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000094a:	00008717          	auipc	a4,0x8
    8000094e:	f5673703          	ld	a4,-170(a4) # 800088a0 <uart_tx_w>
    80000952:	00008797          	auipc	a5,0x8
    80000956:	f467b783          	ld	a5,-186(a5) # 80008898 <uart_tx_r>
    8000095a:	02078793          	addi	a5,a5,32
    sleep(&uart_tx_r, &uart_tx_lock);
    8000095e:	00010997          	auipc	s3,0x10
    80000962:	17a98993          	addi	s3,s3,378 # 80010ad8 <uart_tx_lock>
    80000966:	00008497          	auipc	s1,0x8
    8000096a:	f3248493          	addi	s1,s1,-206 # 80008898 <uart_tx_r>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000096e:	00008917          	auipc	s2,0x8
    80000972:	f3290913          	addi	s2,s2,-206 # 800088a0 <uart_tx_w>
    80000976:	00e79f63          	bne	a5,a4,80000994 <uartputc+0x76>
    sleep(&uart_tx_r, &uart_tx_lock);
    8000097a:	85ce                	mv	a1,s3
    8000097c:	8526                	mv	a0,s1
    8000097e:	00001097          	auipc	ra,0x1
    80000982:	794080e7          	jalr	1940(ra) # 80002112 <sleep>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000986:	00093703          	ld	a4,0(s2)
    8000098a:	609c                	ld	a5,0(s1)
    8000098c:	02078793          	addi	a5,a5,32
    80000990:	fee785e3          	beq	a5,a4,8000097a <uartputc+0x5c>
  uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    80000994:	00010497          	auipc	s1,0x10
    80000998:	14448493          	addi	s1,s1,324 # 80010ad8 <uart_tx_lock>
    8000099c:	01f77793          	andi	a5,a4,31
    800009a0:	97a6                	add	a5,a5,s1
    800009a2:	01478c23          	sb	s4,24(a5)
  uart_tx_w += 1;
    800009a6:	0705                	addi	a4,a4,1
    800009a8:	00008797          	auipc	a5,0x8
    800009ac:	eee7bc23          	sd	a4,-264(a5) # 800088a0 <uart_tx_w>
  uartstart();
    800009b0:	00000097          	auipc	ra,0x0
    800009b4:	ede080e7          	jalr	-290(ra) # 8000088e <uartstart>
  release(&uart_tx_lock);
    800009b8:	8526                	mv	a0,s1
    800009ba:	00000097          	auipc	ra,0x0
    800009be:	334080e7          	jalr	820(ra) # 80000cee <release>
}
    800009c2:	70a2                	ld	ra,40(sp)
    800009c4:	7402                	ld	s0,32(sp)
    800009c6:	64e2                	ld	s1,24(sp)
    800009c8:	6942                	ld	s2,16(sp)
    800009ca:	69a2                	ld	s3,8(sp)
    800009cc:	6a02                	ld	s4,0(sp)
    800009ce:	6145                	addi	sp,sp,48
    800009d0:	8082                	ret
    for(;;)
    800009d2:	a001                	j	800009d2 <uartputc+0xb4>

00000000800009d4 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009d4:	1141                	addi	sp,sp,-16
    800009d6:	e406                	sd	ra,8(sp)
    800009d8:	e022                	sd	s0,0(sp)
    800009da:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    800009dc:	100007b7          	lui	a5,0x10000
    800009e0:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800009e4:	8b85                	andi	a5,a5,1
    800009e6:	cb89                	beqz	a5,800009f8 <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    800009e8:	100007b7          	lui	a5,0x10000
    800009ec:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009f0:	60a2                	ld	ra,8(sp)
    800009f2:	6402                	ld	s0,0(sp)
    800009f4:	0141                	addi	sp,sp,16
    800009f6:	8082                	ret
    return -1;
    800009f8:	557d                	li	a0,-1
    800009fa:	bfdd                	j	800009f0 <uartgetc+0x1c>

00000000800009fc <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009fc:	1101                	addi	sp,sp,-32
    800009fe:	ec06                	sd	ra,24(sp)
    80000a00:	e822                	sd	s0,16(sp)
    80000a02:	e426                	sd	s1,8(sp)
    80000a04:	1000                	addi	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a06:	54fd                	li	s1,-1
    int c = uartgetc();
    80000a08:	00000097          	auipc	ra,0x0
    80000a0c:	fcc080e7          	jalr	-52(ra) # 800009d4 <uartgetc>
    if(c == -1)
    80000a10:	00950763          	beq	a0,s1,80000a1e <uartintr+0x22>
      break;
    consoleintr(c);
    80000a14:	00000097          	auipc	ra,0x0
    80000a18:	8ce080e7          	jalr	-1842(ra) # 800002e2 <consoleintr>
  while(1){
    80000a1c:	b7f5                	j	80000a08 <uartintr+0xc>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    80000a1e:	00010497          	auipc	s1,0x10
    80000a22:	0ba48493          	addi	s1,s1,186 # 80010ad8 <uart_tx_lock>
    80000a26:	8526                	mv	a0,s1
    80000a28:	00000097          	auipc	ra,0x0
    80000a2c:	216080e7          	jalr	534(ra) # 80000c3e <acquire>
  uartstart();
    80000a30:	00000097          	auipc	ra,0x0
    80000a34:	e5e080e7          	jalr	-418(ra) # 8000088e <uartstart>
  release(&uart_tx_lock);
    80000a38:	8526                	mv	a0,s1
    80000a3a:	00000097          	auipc	ra,0x0
    80000a3e:	2b4080e7          	jalr	692(ra) # 80000cee <release>
}
    80000a42:	60e2                	ld	ra,24(sp)
    80000a44:	6442                	ld	s0,16(sp)
    80000a46:	64a2                	ld	s1,8(sp)
    80000a48:	6105                	addi	sp,sp,32
    80000a4a:	8082                	ret

0000000080000a4c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a4c:	1101                	addi	sp,sp,-32
    80000a4e:	ec06                	sd	ra,24(sp)
    80000a50:	e822                	sd	s0,16(sp)
    80000a52:	e426                	sd	s1,8(sp)
    80000a54:	e04a                	sd	s2,0(sp)
    80000a56:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a58:	03451793          	slli	a5,a0,0x34
    80000a5c:	ebb9                	bnez	a5,80000ab2 <kfree+0x66>
    80000a5e:	84aa                	mv	s1,a0
    80000a60:	00021797          	auipc	a5,0x21
    80000a64:	2e078793          	addi	a5,a5,736 # 80021d40 <end>
    80000a68:	04f56563          	bltu	a0,a5,80000ab2 <kfree+0x66>
    80000a6c:	47c5                	li	a5,17
    80000a6e:	07ee                	slli	a5,a5,0x1b
    80000a70:	04f57163          	bgeu	a0,a5,80000ab2 <kfree+0x66>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a74:	6605                	lui	a2,0x1
    80000a76:	4585                	li	a1,1
    80000a78:	00000097          	auipc	ra,0x0
    80000a7c:	2be080e7          	jalr	702(ra) # 80000d36 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a80:	00010917          	auipc	s2,0x10
    80000a84:	09090913          	addi	s2,s2,144 # 80010b10 <kmem>
    80000a88:	854a                	mv	a0,s2
    80000a8a:	00000097          	auipc	ra,0x0
    80000a8e:	1b4080e7          	jalr	436(ra) # 80000c3e <acquire>
  r->next = kmem.freelist;
    80000a92:	01893783          	ld	a5,24(s2)
    80000a96:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a98:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a9c:	854a                	mv	a0,s2
    80000a9e:	00000097          	auipc	ra,0x0
    80000aa2:	250080e7          	jalr	592(ra) # 80000cee <release>
}
    80000aa6:	60e2                	ld	ra,24(sp)
    80000aa8:	6442                	ld	s0,16(sp)
    80000aaa:	64a2                	ld	s1,8(sp)
    80000aac:	6902                	ld	s2,0(sp)
    80000aae:	6105                	addi	sp,sp,32
    80000ab0:	8082                	ret
    panic("kfree");
    80000ab2:	00007517          	auipc	a0,0x7
    80000ab6:	58e50513          	addi	a0,a0,1422 # 80008040 <etext+0x40>
    80000aba:	00000097          	auipc	ra,0x0
    80000abe:	aa6080e7          	jalr	-1370(ra) # 80000560 <panic>

0000000080000ac2 <freerange>:
{
    80000ac2:	7179                	addi	sp,sp,-48
    80000ac4:	f406                	sd	ra,40(sp)
    80000ac6:	f022                	sd	s0,32(sp)
    80000ac8:	ec26                	sd	s1,24(sp)
    80000aca:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000acc:	6785                	lui	a5,0x1
    80000ace:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ad2:	00e504b3          	add	s1,a0,a4
    80000ad6:	777d                	lui	a4,0xfffff
    80000ad8:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ada:	94be                	add	s1,s1,a5
    80000adc:	0295e463          	bltu	a1,s1,80000b04 <freerange+0x42>
    80000ae0:	e84a                	sd	s2,16(sp)
    80000ae2:	e44e                	sd	s3,8(sp)
    80000ae4:	e052                	sd	s4,0(sp)
    80000ae6:	892e                	mv	s2,a1
    kfree(p);
    80000ae8:	8a3a                	mv	s4,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000aea:	89be                	mv	s3,a5
    kfree(p);
    80000aec:	01448533          	add	a0,s1,s4
    80000af0:	00000097          	auipc	ra,0x0
    80000af4:	f5c080e7          	jalr	-164(ra) # 80000a4c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000af8:	94ce                	add	s1,s1,s3
    80000afa:	fe9979e3          	bgeu	s2,s1,80000aec <freerange+0x2a>
    80000afe:	6942                	ld	s2,16(sp)
    80000b00:	69a2                	ld	s3,8(sp)
    80000b02:	6a02                	ld	s4,0(sp)
}
    80000b04:	70a2                	ld	ra,40(sp)
    80000b06:	7402                	ld	s0,32(sp)
    80000b08:	64e2                	ld	s1,24(sp)
    80000b0a:	6145                	addi	sp,sp,48
    80000b0c:	8082                	ret

0000000080000b0e <kinit>:
{
    80000b0e:	1141                	addi	sp,sp,-16
    80000b10:	e406                	sd	ra,8(sp)
    80000b12:	e022                	sd	s0,0(sp)
    80000b14:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b16:	00007597          	auipc	a1,0x7
    80000b1a:	53258593          	addi	a1,a1,1330 # 80008048 <etext+0x48>
    80000b1e:	00010517          	auipc	a0,0x10
    80000b22:	ff250513          	addi	a0,a0,-14 # 80010b10 <kmem>
    80000b26:	00000097          	auipc	ra,0x0
    80000b2a:	084080e7          	jalr	132(ra) # 80000baa <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b2e:	45c5                	li	a1,17
    80000b30:	05ee                	slli	a1,a1,0x1b
    80000b32:	00021517          	auipc	a0,0x21
    80000b36:	20e50513          	addi	a0,a0,526 # 80021d40 <end>
    80000b3a:	00000097          	auipc	ra,0x0
    80000b3e:	f88080e7          	jalr	-120(ra) # 80000ac2 <freerange>
}
    80000b42:	60a2                	ld	ra,8(sp)
    80000b44:	6402                	ld	s0,0(sp)
    80000b46:	0141                	addi	sp,sp,16
    80000b48:	8082                	ret

0000000080000b4a <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b4a:	1101                	addi	sp,sp,-32
    80000b4c:	ec06                	sd	ra,24(sp)
    80000b4e:	e822                	sd	s0,16(sp)
    80000b50:	e426                	sd	s1,8(sp)
    80000b52:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b54:	00010497          	auipc	s1,0x10
    80000b58:	fbc48493          	addi	s1,s1,-68 # 80010b10 <kmem>
    80000b5c:	8526                	mv	a0,s1
    80000b5e:	00000097          	auipc	ra,0x0
    80000b62:	0e0080e7          	jalr	224(ra) # 80000c3e <acquire>
  r = kmem.freelist;
    80000b66:	6c84                	ld	s1,24(s1)
  if(r)
    80000b68:	c885                	beqz	s1,80000b98 <kalloc+0x4e>
    kmem.freelist = r->next;
    80000b6a:	609c                	ld	a5,0(s1)
    80000b6c:	00010517          	auipc	a0,0x10
    80000b70:	fa450513          	addi	a0,a0,-92 # 80010b10 <kmem>
    80000b74:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b76:	00000097          	auipc	ra,0x0
    80000b7a:	178080e7          	jalr	376(ra) # 80000cee <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b7e:	6605                	lui	a2,0x1
    80000b80:	4595                	li	a1,5
    80000b82:	8526                	mv	a0,s1
    80000b84:	00000097          	auipc	ra,0x0
    80000b88:	1b2080e7          	jalr	434(ra) # 80000d36 <memset>
  return (void*)r;
}
    80000b8c:	8526                	mv	a0,s1
    80000b8e:	60e2                	ld	ra,24(sp)
    80000b90:	6442                	ld	s0,16(sp)
    80000b92:	64a2                	ld	s1,8(sp)
    80000b94:	6105                	addi	sp,sp,32
    80000b96:	8082                	ret
  release(&kmem.lock);
    80000b98:	00010517          	auipc	a0,0x10
    80000b9c:	f7850513          	addi	a0,a0,-136 # 80010b10 <kmem>
    80000ba0:	00000097          	auipc	ra,0x0
    80000ba4:	14e080e7          	jalr	334(ra) # 80000cee <release>
  if(r)
    80000ba8:	b7d5                	j	80000b8c <kalloc+0x42>

0000000080000baa <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000baa:	1141                	addi	sp,sp,-16
    80000bac:	e406                	sd	ra,8(sp)
    80000bae:	e022                	sd	s0,0(sp)
    80000bb0:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bb2:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bb4:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bb8:	00053823          	sd	zero,16(a0)
}
    80000bbc:	60a2                	ld	ra,8(sp)
    80000bbe:	6402                	ld	s0,0(sp)
    80000bc0:	0141                	addi	sp,sp,16
    80000bc2:	8082                	ret

0000000080000bc4 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bc4:	411c                	lw	a5,0(a0)
    80000bc6:	e399                	bnez	a5,80000bcc <holding+0x8>
    80000bc8:	4501                	li	a0,0
  return r;
}
    80000bca:	8082                	ret
{
    80000bcc:	1101                	addi	sp,sp,-32
    80000bce:	ec06                	sd	ra,24(sp)
    80000bd0:	e822                	sd	s0,16(sp)
    80000bd2:	e426                	sd	s1,8(sp)
    80000bd4:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bd6:	6904                	ld	s1,16(a0)
    80000bd8:	00001097          	auipc	ra,0x1
    80000bdc:	e70080e7          	jalr	-400(ra) # 80001a48 <mycpu>
    80000be0:	40a48533          	sub	a0,s1,a0
    80000be4:	00153513          	seqz	a0,a0
}
    80000be8:	60e2                	ld	ra,24(sp)
    80000bea:	6442                	ld	s0,16(sp)
    80000bec:	64a2                	ld	s1,8(sp)
    80000bee:	6105                	addi	sp,sp,32
    80000bf0:	8082                	ret

0000000080000bf2 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000bf2:	1101                	addi	sp,sp,-32
    80000bf4:	ec06                	sd	ra,24(sp)
    80000bf6:	e822                	sd	s0,16(sp)
    80000bf8:	e426                	sd	s1,8(sp)
    80000bfa:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bfc:	100024f3          	csrr	s1,sstatus
    80000c00:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000c04:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c06:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000c0a:	00001097          	auipc	ra,0x1
    80000c0e:	e3e080e7          	jalr	-450(ra) # 80001a48 <mycpu>
    80000c12:	5d3c                	lw	a5,120(a0)
    80000c14:	cf89                	beqz	a5,80000c2e <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c16:	00001097          	auipc	ra,0x1
    80000c1a:	e32080e7          	jalr	-462(ra) # 80001a48 <mycpu>
    80000c1e:	5d3c                	lw	a5,120(a0)
    80000c20:	2785                	addiw	a5,a5,1
    80000c22:	dd3c                	sw	a5,120(a0)
}
    80000c24:	60e2                	ld	ra,24(sp)
    80000c26:	6442                	ld	s0,16(sp)
    80000c28:	64a2                	ld	s1,8(sp)
    80000c2a:	6105                	addi	sp,sp,32
    80000c2c:	8082                	ret
    mycpu()->intena = old;
    80000c2e:	00001097          	auipc	ra,0x1
    80000c32:	e1a080e7          	jalr	-486(ra) # 80001a48 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c36:	8085                	srli	s1,s1,0x1
    80000c38:	8885                	andi	s1,s1,1
    80000c3a:	dd64                	sw	s1,124(a0)
    80000c3c:	bfe9                	j	80000c16 <push_off+0x24>

0000000080000c3e <acquire>:
{
    80000c3e:	1101                	addi	sp,sp,-32
    80000c40:	ec06                	sd	ra,24(sp)
    80000c42:	e822                	sd	s0,16(sp)
    80000c44:	e426                	sd	s1,8(sp)
    80000c46:	1000                	addi	s0,sp,32
    80000c48:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c4a:	00000097          	auipc	ra,0x0
    80000c4e:	fa8080e7          	jalr	-88(ra) # 80000bf2 <push_off>
  if(holding(lk))
    80000c52:	8526                	mv	a0,s1
    80000c54:	00000097          	auipc	ra,0x0
    80000c58:	f70080e7          	jalr	-144(ra) # 80000bc4 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c5c:	4705                	li	a4,1
  if(holding(lk))
    80000c5e:	e115                	bnez	a0,80000c82 <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c60:	87ba                	mv	a5,a4
    80000c62:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c66:	2781                	sext.w	a5,a5
    80000c68:	ffe5                	bnez	a5,80000c60 <acquire+0x22>
  __sync_synchronize();
    80000c6a:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000c6e:	00001097          	auipc	ra,0x1
    80000c72:	dda080e7          	jalr	-550(ra) # 80001a48 <mycpu>
    80000c76:	e888                	sd	a0,16(s1)
}
    80000c78:	60e2                	ld	ra,24(sp)
    80000c7a:	6442                	ld	s0,16(sp)
    80000c7c:	64a2                	ld	s1,8(sp)
    80000c7e:	6105                	addi	sp,sp,32
    80000c80:	8082                	ret
    panic("acquire");
    80000c82:	00007517          	auipc	a0,0x7
    80000c86:	3ce50513          	addi	a0,a0,974 # 80008050 <etext+0x50>
    80000c8a:	00000097          	auipc	ra,0x0
    80000c8e:	8d6080e7          	jalr	-1834(ra) # 80000560 <panic>

0000000080000c92 <pop_off>:

void
pop_off(void)
{
    80000c92:	1141                	addi	sp,sp,-16
    80000c94:	e406                	sd	ra,8(sp)
    80000c96:	e022                	sd	s0,0(sp)
    80000c98:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c9a:	00001097          	auipc	ra,0x1
    80000c9e:	dae080e7          	jalr	-594(ra) # 80001a48 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000ca2:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000ca6:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000ca8:	e39d                	bnez	a5,80000cce <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000caa:	5d3c                	lw	a5,120(a0)
    80000cac:	02f05963          	blez	a5,80000cde <pop_off+0x4c>
    panic("pop_off");
  c->noff -= 1;
    80000cb0:	37fd                	addiw	a5,a5,-1
    80000cb2:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000cb4:	eb89                	bnez	a5,80000cc6 <pop_off+0x34>
    80000cb6:	5d7c                	lw	a5,124(a0)
    80000cb8:	c799                	beqz	a5,80000cc6 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000cba:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000cbe:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000cc2:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000cc6:	60a2                	ld	ra,8(sp)
    80000cc8:	6402                	ld	s0,0(sp)
    80000cca:	0141                	addi	sp,sp,16
    80000ccc:	8082                	ret
    panic("pop_off - interruptible");
    80000cce:	00007517          	auipc	a0,0x7
    80000cd2:	38a50513          	addi	a0,a0,906 # 80008058 <etext+0x58>
    80000cd6:	00000097          	auipc	ra,0x0
    80000cda:	88a080e7          	jalr	-1910(ra) # 80000560 <panic>
    panic("pop_off");
    80000cde:	00007517          	auipc	a0,0x7
    80000ce2:	39250513          	addi	a0,a0,914 # 80008070 <etext+0x70>
    80000ce6:	00000097          	auipc	ra,0x0
    80000cea:	87a080e7          	jalr	-1926(ra) # 80000560 <panic>

0000000080000cee <release>:
{
    80000cee:	1101                	addi	sp,sp,-32
    80000cf0:	ec06                	sd	ra,24(sp)
    80000cf2:	e822                	sd	s0,16(sp)
    80000cf4:	e426                	sd	s1,8(sp)
    80000cf6:	1000                	addi	s0,sp,32
    80000cf8:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000cfa:	00000097          	auipc	ra,0x0
    80000cfe:	eca080e7          	jalr	-310(ra) # 80000bc4 <holding>
    80000d02:	c115                	beqz	a0,80000d26 <release+0x38>
  lk->cpu = 0;
    80000d04:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000d08:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000d0c:	0310000f          	fence	rw,w
    80000d10:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000d14:	00000097          	auipc	ra,0x0
    80000d18:	f7e080e7          	jalr	-130(ra) # 80000c92 <pop_off>
}
    80000d1c:	60e2                	ld	ra,24(sp)
    80000d1e:	6442                	ld	s0,16(sp)
    80000d20:	64a2                	ld	s1,8(sp)
    80000d22:	6105                	addi	sp,sp,32
    80000d24:	8082                	ret
    panic("release");
    80000d26:	00007517          	auipc	a0,0x7
    80000d2a:	35250513          	addi	a0,a0,850 # 80008078 <etext+0x78>
    80000d2e:	00000097          	auipc	ra,0x0
    80000d32:	832080e7          	jalr	-1998(ra) # 80000560 <panic>

0000000080000d36 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000d36:	1141                	addi	sp,sp,-16
    80000d38:	e406                	sd	ra,8(sp)
    80000d3a:	e022                	sd	s0,0(sp)
    80000d3c:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d3e:	ca19                	beqz	a2,80000d54 <memset+0x1e>
    80000d40:	87aa                	mv	a5,a0
    80000d42:	1602                	slli	a2,a2,0x20
    80000d44:	9201                	srli	a2,a2,0x20
    80000d46:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d4a:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000d4e:	0785                	addi	a5,a5,1
    80000d50:	fee79de3          	bne	a5,a4,80000d4a <memset+0x14>
  }
  return dst;
}
    80000d54:	60a2                	ld	ra,8(sp)
    80000d56:	6402                	ld	s0,0(sp)
    80000d58:	0141                	addi	sp,sp,16
    80000d5a:	8082                	ret

0000000080000d5c <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d5c:	1141                	addi	sp,sp,-16
    80000d5e:	e406                	sd	ra,8(sp)
    80000d60:	e022                	sd	s0,0(sp)
    80000d62:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000d64:	ca0d                	beqz	a2,80000d96 <memcmp+0x3a>
    80000d66:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000d6a:	1682                	slli	a3,a3,0x20
    80000d6c:	9281                	srli	a3,a3,0x20
    80000d6e:	0685                	addi	a3,a3,1
    80000d70:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000d72:	00054783          	lbu	a5,0(a0)
    80000d76:	0005c703          	lbu	a4,0(a1)
    80000d7a:	00e79863          	bne	a5,a4,80000d8a <memcmp+0x2e>
      return *s1 - *s2;
    s1++, s2++;
    80000d7e:	0505                	addi	a0,a0,1
    80000d80:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000d82:	fed518e3          	bne	a0,a3,80000d72 <memcmp+0x16>
  }

  return 0;
    80000d86:	4501                	li	a0,0
    80000d88:	a019                	j	80000d8e <memcmp+0x32>
      return *s1 - *s2;
    80000d8a:	40e7853b          	subw	a0,a5,a4
}
    80000d8e:	60a2                	ld	ra,8(sp)
    80000d90:	6402                	ld	s0,0(sp)
    80000d92:	0141                	addi	sp,sp,16
    80000d94:	8082                	ret
  return 0;
    80000d96:	4501                	li	a0,0
    80000d98:	bfdd                	j	80000d8e <memcmp+0x32>

0000000080000d9a <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d9a:	1141                	addi	sp,sp,-16
    80000d9c:	e406                	sd	ra,8(sp)
    80000d9e:	e022                	sd	s0,0(sp)
    80000da0:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000da2:	c205                	beqz	a2,80000dc2 <memmove+0x28>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000da4:	02a5e363          	bltu	a1,a0,80000dca <memmove+0x30>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000da8:	1602                	slli	a2,a2,0x20
    80000daa:	9201                	srli	a2,a2,0x20
    80000dac:	00c587b3          	add	a5,a1,a2
{
    80000db0:	872a                	mv	a4,a0
      *d++ = *s++;
    80000db2:	0585                	addi	a1,a1,1
    80000db4:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdd2c1>
    80000db6:	fff5c683          	lbu	a3,-1(a1)
    80000dba:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000dbe:	feb79ae3          	bne	a5,a1,80000db2 <memmove+0x18>

  return dst;
}
    80000dc2:	60a2                	ld	ra,8(sp)
    80000dc4:	6402                	ld	s0,0(sp)
    80000dc6:	0141                	addi	sp,sp,16
    80000dc8:	8082                	ret
  if(s < d && s + n > d){
    80000dca:	02061693          	slli	a3,a2,0x20
    80000dce:	9281                	srli	a3,a3,0x20
    80000dd0:	00d58733          	add	a4,a1,a3
    80000dd4:	fce57ae3          	bgeu	a0,a4,80000da8 <memmove+0xe>
    d += n;
    80000dd8:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000dda:	fff6079b          	addiw	a5,a2,-1
    80000dde:	1782                	slli	a5,a5,0x20
    80000de0:	9381                	srli	a5,a5,0x20
    80000de2:	fff7c793          	not	a5,a5
    80000de6:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000de8:	177d                	addi	a4,a4,-1
    80000dea:	16fd                	addi	a3,a3,-1
    80000dec:	00074603          	lbu	a2,0(a4)
    80000df0:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000df4:	fee79ae3          	bne	a5,a4,80000de8 <memmove+0x4e>
    80000df8:	b7e9                	j	80000dc2 <memmove+0x28>

0000000080000dfa <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000dfa:	1141                	addi	sp,sp,-16
    80000dfc:	e406                	sd	ra,8(sp)
    80000dfe:	e022                	sd	s0,0(sp)
    80000e00:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000e02:	00000097          	auipc	ra,0x0
    80000e06:	f98080e7          	jalr	-104(ra) # 80000d9a <memmove>
}
    80000e0a:	60a2                	ld	ra,8(sp)
    80000e0c:	6402                	ld	s0,0(sp)
    80000e0e:	0141                	addi	sp,sp,16
    80000e10:	8082                	ret

0000000080000e12 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000e12:	1141                	addi	sp,sp,-16
    80000e14:	e406                	sd	ra,8(sp)
    80000e16:	e022                	sd	s0,0(sp)
    80000e18:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000e1a:	ce11                	beqz	a2,80000e36 <strncmp+0x24>
    80000e1c:	00054783          	lbu	a5,0(a0)
    80000e20:	cf89                	beqz	a5,80000e3a <strncmp+0x28>
    80000e22:	0005c703          	lbu	a4,0(a1)
    80000e26:	00f71a63          	bne	a4,a5,80000e3a <strncmp+0x28>
    n--, p++, q++;
    80000e2a:	367d                	addiw	a2,a2,-1
    80000e2c:	0505                	addi	a0,a0,1
    80000e2e:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000e30:	f675                	bnez	a2,80000e1c <strncmp+0xa>
  if(n == 0)
    return 0;
    80000e32:	4501                	li	a0,0
    80000e34:	a801                	j	80000e44 <strncmp+0x32>
    80000e36:	4501                	li	a0,0
    80000e38:	a031                	j	80000e44 <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000e3a:	00054503          	lbu	a0,0(a0)
    80000e3e:	0005c783          	lbu	a5,0(a1)
    80000e42:	9d1d                	subw	a0,a0,a5
}
    80000e44:	60a2                	ld	ra,8(sp)
    80000e46:	6402                	ld	s0,0(sp)
    80000e48:	0141                	addi	sp,sp,16
    80000e4a:	8082                	ret

0000000080000e4c <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000e4c:	1141                	addi	sp,sp,-16
    80000e4e:	e406                	sd	ra,8(sp)
    80000e50:	e022                	sd	s0,0(sp)
    80000e52:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000e54:	87aa                	mv	a5,a0
    80000e56:	86b2                	mv	a3,a2
    80000e58:	367d                	addiw	a2,a2,-1
    80000e5a:	02d05563          	blez	a3,80000e84 <strncpy+0x38>
    80000e5e:	0785                	addi	a5,a5,1
    80000e60:	0005c703          	lbu	a4,0(a1)
    80000e64:	fee78fa3          	sb	a4,-1(a5)
    80000e68:	0585                	addi	a1,a1,1
    80000e6a:	f775                	bnez	a4,80000e56 <strncpy+0xa>
    ;
  while(n-- > 0)
    80000e6c:	873e                	mv	a4,a5
    80000e6e:	00c05b63          	blez	a2,80000e84 <strncpy+0x38>
    80000e72:	9fb5                	addw	a5,a5,a3
    80000e74:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e76:	0705                	addi	a4,a4,1
    80000e78:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000e7c:	40e786bb          	subw	a3,a5,a4
    80000e80:	fed04be3          	bgtz	a3,80000e76 <strncpy+0x2a>
  return os;
}
    80000e84:	60a2                	ld	ra,8(sp)
    80000e86:	6402                	ld	s0,0(sp)
    80000e88:	0141                	addi	sp,sp,16
    80000e8a:	8082                	ret

0000000080000e8c <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e8c:	1141                	addi	sp,sp,-16
    80000e8e:	e406                	sd	ra,8(sp)
    80000e90:	e022                	sd	s0,0(sp)
    80000e92:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e94:	02c05363          	blez	a2,80000eba <safestrcpy+0x2e>
    80000e98:	fff6069b          	addiw	a3,a2,-1
    80000e9c:	1682                	slli	a3,a3,0x20
    80000e9e:	9281                	srli	a3,a3,0x20
    80000ea0:	96ae                	add	a3,a3,a1
    80000ea2:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000ea4:	00d58963          	beq	a1,a3,80000eb6 <safestrcpy+0x2a>
    80000ea8:	0585                	addi	a1,a1,1
    80000eaa:	0785                	addi	a5,a5,1
    80000eac:	fff5c703          	lbu	a4,-1(a1)
    80000eb0:	fee78fa3          	sb	a4,-1(a5)
    80000eb4:	fb65                	bnez	a4,80000ea4 <safestrcpy+0x18>
    ;
  *s = 0;
    80000eb6:	00078023          	sb	zero,0(a5)
  return os;
}
    80000eba:	60a2                	ld	ra,8(sp)
    80000ebc:	6402                	ld	s0,0(sp)
    80000ebe:	0141                	addi	sp,sp,16
    80000ec0:	8082                	ret

0000000080000ec2 <strlen>:

int
strlen(const char *s)
{
    80000ec2:	1141                	addi	sp,sp,-16
    80000ec4:	e406                	sd	ra,8(sp)
    80000ec6:	e022                	sd	s0,0(sp)
    80000ec8:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000eca:	00054783          	lbu	a5,0(a0)
    80000ece:	cf99                	beqz	a5,80000eec <strlen+0x2a>
    80000ed0:	0505                	addi	a0,a0,1
    80000ed2:	87aa                	mv	a5,a0
    80000ed4:	86be                	mv	a3,a5
    80000ed6:	0785                	addi	a5,a5,1
    80000ed8:	fff7c703          	lbu	a4,-1(a5)
    80000edc:	ff65                	bnez	a4,80000ed4 <strlen+0x12>
    80000ede:	40a6853b          	subw	a0,a3,a0
    80000ee2:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000ee4:	60a2                	ld	ra,8(sp)
    80000ee6:	6402                	ld	s0,0(sp)
    80000ee8:	0141                	addi	sp,sp,16
    80000eea:	8082                	ret
  for(n = 0; s[n]; n++)
    80000eec:	4501                	li	a0,0
    80000eee:	bfdd                	j	80000ee4 <strlen+0x22>

0000000080000ef0 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000ef0:	1141                	addi	sp,sp,-16
    80000ef2:	e406                	sd	ra,8(sp)
    80000ef4:	e022                	sd	s0,0(sp)
    80000ef6:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000ef8:	00001097          	auipc	ra,0x1
    80000efc:	b3c080e7          	jalr	-1220(ra) # 80001a34 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000f00:	00008717          	auipc	a4,0x8
    80000f04:	9a870713          	addi	a4,a4,-1624 # 800088a8 <started>
  if(cpuid() == 0){
    80000f08:	c139                	beqz	a0,80000f4e <main+0x5e>
    while(started == 0)
    80000f0a:	431c                	lw	a5,0(a4)
    80000f0c:	2781                	sext.w	a5,a5
    80000f0e:	dff5                	beqz	a5,80000f0a <main+0x1a>
      ;
    __sync_synchronize();
    80000f10:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000f14:	00001097          	auipc	ra,0x1
    80000f18:	b20080e7          	jalr	-1248(ra) # 80001a34 <cpuid>
    80000f1c:	85aa                	mv	a1,a0
    80000f1e:	00007517          	auipc	a0,0x7
    80000f22:	17a50513          	addi	a0,a0,378 # 80008098 <etext+0x98>
    80000f26:	fffff097          	auipc	ra,0xfffff
    80000f2a:	684080e7          	jalr	1668(ra) # 800005aa <printf>
    kvminithart();    // turn on paging
    80000f2e:	00000097          	auipc	ra,0x0
    80000f32:	0d8080e7          	jalr	216(ra) # 80001006 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000f36:	00001097          	auipc	ra,0x1
    80000f3a:	7cc080e7          	jalr	1996(ra) # 80002702 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000f3e:	00005097          	auipc	ra,0x5
    80000f42:	e76080e7          	jalr	-394(ra) # 80005db4 <plicinithart>
  }

  scheduler();        
    80000f46:	00001097          	auipc	ra,0x1
    80000f4a:	01a080e7          	jalr	26(ra) # 80001f60 <scheduler>
    consoleinit();
    80000f4e:	fffff097          	auipc	ra,0xfffff
    80000f52:	534080e7          	jalr	1332(ra) # 80000482 <consoleinit>
    printfinit();
    80000f56:	00000097          	auipc	ra,0x0
    80000f5a:	85e080e7          	jalr	-1954(ra) # 800007b4 <printfinit>
    printf("\n");
    80000f5e:	00007517          	auipc	a0,0x7
    80000f62:	0b250513          	addi	a0,a0,178 # 80008010 <etext+0x10>
    80000f66:	fffff097          	auipc	ra,0xfffff
    80000f6a:	644080e7          	jalr	1604(ra) # 800005aa <printf>
    printf("xv6 kernel is booting\n");
    80000f6e:	00007517          	auipc	a0,0x7
    80000f72:	11250513          	addi	a0,a0,274 # 80008080 <etext+0x80>
    80000f76:	fffff097          	auipc	ra,0xfffff
    80000f7a:	634080e7          	jalr	1588(ra) # 800005aa <printf>
    printf("\n");
    80000f7e:	00007517          	auipc	a0,0x7
    80000f82:	09250513          	addi	a0,a0,146 # 80008010 <etext+0x10>
    80000f86:	fffff097          	auipc	ra,0xfffff
    80000f8a:	624080e7          	jalr	1572(ra) # 800005aa <printf>
    kinit();         // physical page allocator
    80000f8e:	00000097          	auipc	ra,0x0
    80000f92:	b80080e7          	jalr	-1152(ra) # 80000b0e <kinit>
    kvminit();       // create kernel page table
    80000f96:	00000097          	auipc	ra,0x0
    80000f9a:	32a080e7          	jalr	810(ra) # 800012c0 <kvminit>
    kvminithart();   // turn on paging
    80000f9e:	00000097          	auipc	ra,0x0
    80000fa2:	068080e7          	jalr	104(ra) # 80001006 <kvminithart>
    procinit();      // process table
    80000fa6:	00001097          	auipc	ra,0x1
    80000faa:	9d2080e7          	jalr	-1582(ra) # 80001978 <procinit>
    trapinit();      // trap vectors
    80000fae:	00001097          	auipc	ra,0x1
    80000fb2:	72c080e7          	jalr	1836(ra) # 800026da <trapinit>
    trapinithart();  // install kernel trap vector
    80000fb6:	00001097          	auipc	ra,0x1
    80000fba:	74c080e7          	jalr	1868(ra) # 80002702 <trapinithart>
    plicinit();      // set up interrupt controller
    80000fbe:	00005097          	auipc	ra,0x5
    80000fc2:	ddc080e7          	jalr	-548(ra) # 80005d9a <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000fc6:	00005097          	auipc	ra,0x5
    80000fca:	dee080e7          	jalr	-530(ra) # 80005db4 <plicinithart>
    binit();         // buffer cache
    80000fce:	00002097          	auipc	ra,0x2
    80000fd2:	e78080e7          	jalr	-392(ra) # 80002e46 <binit>
    iinit();         // inode table
    80000fd6:	00002097          	auipc	ra,0x2
    80000fda:	508080e7          	jalr	1288(ra) # 800034de <iinit>
    fileinit();      // file table
    80000fde:	00003097          	auipc	ra,0x3
    80000fe2:	4da080e7          	jalr	1242(ra) # 800044b8 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000fe6:	00005097          	auipc	ra,0x5
    80000fea:	ed6080e7          	jalr	-298(ra) # 80005ebc <virtio_disk_init>
    userinit();      // first user process
    80000fee:	00001097          	auipc	ra,0x1
    80000ff2:	d52080e7          	jalr	-686(ra) # 80001d40 <userinit>
    __sync_synchronize();
    80000ff6:	0330000f          	fence	rw,rw
    started = 1;
    80000ffa:	4785                	li	a5,1
    80000ffc:	00008717          	auipc	a4,0x8
    80001000:	8af72623          	sw	a5,-1876(a4) # 800088a8 <started>
    80001004:	b789                	j	80000f46 <main+0x56>

0000000080001006 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80001006:	1141                	addi	sp,sp,-16
    80001008:	e406                	sd	ra,8(sp)
    8000100a:	e022                	sd	s0,0(sp)
    8000100c:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    8000100e:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80001012:	00008797          	auipc	a5,0x8
    80001016:	89e7b783          	ld	a5,-1890(a5) # 800088b0 <kernel_pagetable>
    8000101a:	83b1                	srli	a5,a5,0xc
    8000101c:	577d                	li	a4,-1
    8000101e:	177e                	slli	a4,a4,0x3f
    80001020:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80001022:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80001026:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    8000102a:	60a2                	ld	ra,8(sp)
    8000102c:	6402                	ld	s0,0(sp)
    8000102e:	0141                	addi	sp,sp,16
    80001030:	8082                	ret

0000000080001032 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001032:	7139                	addi	sp,sp,-64
    80001034:	fc06                	sd	ra,56(sp)
    80001036:	f822                	sd	s0,48(sp)
    80001038:	f426                	sd	s1,40(sp)
    8000103a:	f04a                	sd	s2,32(sp)
    8000103c:	ec4e                	sd	s3,24(sp)
    8000103e:	e852                	sd	s4,16(sp)
    80001040:	e456                	sd	s5,8(sp)
    80001042:	e05a                	sd	s6,0(sp)
    80001044:	0080                	addi	s0,sp,64
    80001046:	84aa                	mv	s1,a0
    80001048:	89ae                	mv	s3,a1
    8000104a:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    8000104c:	57fd                	li	a5,-1
    8000104e:	83e9                	srli	a5,a5,0x1a
    80001050:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80001052:	4b31                	li	s6,12
  if(va >= MAXVA)
    80001054:	04b7e263          	bltu	a5,a1,80001098 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80001058:	0149d933          	srl	s2,s3,s4
    8000105c:	1ff97913          	andi	s2,s2,511
    80001060:	090e                	slli	s2,s2,0x3
    80001062:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80001064:	00093483          	ld	s1,0(s2)
    80001068:	0014f793          	andi	a5,s1,1
    8000106c:	cf95                	beqz	a5,800010a8 <walk+0x76>
      pagetable = (pagetable_t)PTE2PA(*pte);
    8000106e:	80a9                	srli	s1,s1,0xa
    80001070:	04b2                	slli	s1,s1,0xc
  for(int level = 2; level > 0; level--) {
    80001072:	3a5d                	addiw	s4,s4,-9
    80001074:	ff6a12e3          	bne	s4,s6,80001058 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80001078:	00c9d513          	srli	a0,s3,0xc
    8000107c:	1ff57513          	andi	a0,a0,511
    80001080:	050e                	slli	a0,a0,0x3
    80001082:	9526                	add	a0,a0,s1
}
    80001084:	70e2                	ld	ra,56(sp)
    80001086:	7442                	ld	s0,48(sp)
    80001088:	74a2                	ld	s1,40(sp)
    8000108a:	7902                	ld	s2,32(sp)
    8000108c:	69e2                	ld	s3,24(sp)
    8000108e:	6a42                	ld	s4,16(sp)
    80001090:	6aa2                	ld	s5,8(sp)
    80001092:	6b02                	ld	s6,0(sp)
    80001094:	6121                	addi	sp,sp,64
    80001096:	8082                	ret
    panic("walk");
    80001098:	00007517          	auipc	a0,0x7
    8000109c:	01850513          	addi	a0,a0,24 # 800080b0 <etext+0xb0>
    800010a0:	fffff097          	auipc	ra,0xfffff
    800010a4:	4c0080e7          	jalr	1216(ra) # 80000560 <panic>
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    800010a8:	020a8663          	beqz	s5,800010d4 <walk+0xa2>
    800010ac:	00000097          	auipc	ra,0x0
    800010b0:	a9e080e7          	jalr	-1378(ra) # 80000b4a <kalloc>
    800010b4:	84aa                	mv	s1,a0
    800010b6:	d579                	beqz	a0,80001084 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    800010b8:	6605                	lui	a2,0x1
    800010ba:	4581                	li	a1,0
    800010bc:	00000097          	auipc	ra,0x0
    800010c0:	c7a080e7          	jalr	-902(ra) # 80000d36 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    800010c4:	00c4d793          	srli	a5,s1,0xc
    800010c8:	07aa                	slli	a5,a5,0xa
    800010ca:	0017e793          	ori	a5,a5,1
    800010ce:	00f93023          	sd	a5,0(s2)
    800010d2:	b745                	j	80001072 <walk+0x40>
        return 0;
    800010d4:	4501                	li	a0,0
    800010d6:	b77d                	j	80001084 <walk+0x52>

00000000800010d8 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    800010d8:	57fd                	li	a5,-1
    800010da:	83e9                	srli	a5,a5,0x1a
    800010dc:	00b7f463          	bgeu	a5,a1,800010e4 <walkaddr+0xc>
    return 0;
    800010e0:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    800010e2:	8082                	ret
{
    800010e4:	1141                	addi	sp,sp,-16
    800010e6:	e406                	sd	ra,8(sp)
    800010e8:	e022                	sd	s0,0(sp)
    800010ea:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800010ec:	4601                	li	a2,0
    800010ee:	00000097          	auipc	ra,0x0
    800010f2:	f44080e7          	jalr	-188(ra) # 80001032 <walk>
  if(pte == 0)
    800010f6:	c105                	beqz	a0,80001116 <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    800010f8:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    800010fa:	0117f693          	andi	a3,a5,17
    800010fe:	4745                	li	a4,17
    return 0;
    80001100:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80001102:	00e68663          	beq	a3,a4,8000110e <walkaddr+0x36>
}
    80001106:	60a2                	ld	ra,8(sp)
    80001108:	6402                	ld	s0,0(sp)
    8000110a:	0141                	addi	sp,sp,16
    8000110c:	8082                	ret
  pa = PTE2PA(*pte);
    8000110e:	83a9                	srli	a5,a5,0xa
    80001110:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001114:	bfcd                	j	80001106 <walkaddr+0x2e>
    return 0;
    80001116:	4501                	li	a0,0
    80001118:	b7fd                	j	80001106 <walkaddr+0x2e>

000000008000111a <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    8000111a:	715d                	addi	sp,sp,-80
    8000111c:	e486                	sd	ra,72(sp)
    8000111e:	e0a2                	sd	s0,64(sp)
    80001120:	fc26                	sd	s1,56(sp)
    80001122:	f84a                	sd	s2,48(sp)
    80001124:	f44e                	sd	s3,40(sp)
    80001126:	f052                	sd	s4,32(sp)
    80001128:	ec56                	sd	s5,24(sp)
    8000112a:	e85a                	sd	s6,16(sp)
    8000112c:	e45e                	sd	s7,8(sp)
    8000112e:	e062                	sd	s8,0(sp)
    80001130:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if(size == 0)
    80001132:	ca21                	beqz	a2,80001182 <mappages+0x68>
    80001134:	8aaa                	mv	s5,a0
    80001136:	8b3a                	mv	s6,a4
    panic("mappages: size");
  
  a = PGROUNDDOWN(va);
    80001138:	777d                	lui	a4,0xfffff
    8000113a:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    8000113e:	fff58993          	addi	s3,a1,-1
    80001142:	99b2                	add	s3,s3,a2
    80001144:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    80001148:	893e                	mv	s2,a5
    8000114a:	40f68a33          	sub	s4,a3,a5
  for(;;){
    if((pte = walk(pagetable, a, 1)) == 0)
    8000114e:	4b85                	li	s7,1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80001150:	6c05                	lui	s8,0x1
    80001152:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    80001156:	865e                	mv	a2,s7
    80001158:	85ca                	mv	a1,s2
    8000115a:	8556                	mv	a0,s5
    8000115c:	00000097          	auipc	ra,0x0
    80001160:	ed6080e7          	jalr	-298(ra) # 80001032 <walk>
    80001164:	cd1d                	beqz	a0,800011a2 <mappages+0x88>
    if(*pte & PTE_V)
    80001166:	611c                	ld	a5,0(a0)
    80001168:	8b85                	andi	a5,a5,1
    8000116a:	e785                	bnez	a5,80001192 <mappages+0x78>
    *pte = PA2PTE(pa) | perm | PTE_V;
    8000116c:	80b1                	srli	s1,s1,0xc
    8000116e:	04aa                	slli	s1,s1,0xa
    80001170:	0164e4b3          	or	s1,s1,s6
    80001174:	0014e493          	ori	s1,s1,1
    80001178:	e104                	sd	s1,0(a0)
    if(a == last)
    8000117a:	05390163          	beq	s2,s3,800011bc <mappages+0xa2>
    a += PGSIZE;
    8000117e:	9962                	add	s2,s2,s8
    if((pte = walk(pagetable, a, 1)) == 0)
    80001180:	bfc9                	j	80001152 <mappages+0x38>
    panic("mappages: size");
    80001182:	00007517          	auipc	a0,0x7
    80001186:	f3650513          	addi	a0,a0,-202 # 800080b8 <etext+0xb8>
    8000118a:	fffff097          	auipc	ra,0xfffff
    8000118e:	3d6080e7          	jalr	982(ra) # 80000560 <panic>
      panic("mappages: remap");
    80001192:	00007517          	auipc	a0,0x7
    80001196:	f3650513          	addi	a0,a0,-202 # 800080c8 <etext+0xc8>
    8000119a:	fffff097          	auipc	ra,0xfffff
    8000119e:	3c6080e7          	jalr	966(ra) # 80000560 <panic>
      return -1;
    800011a2:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800011a4:	60a6                	ld	ra,72(sp)
    800011a6:	6406                	ld	s0,64(sp)
    800011a8:	74e2                	ld	s1,56(sp)
    800011aa:	7942                	ld	s2,48(sp)
    800011ac:	79a2                	ld	s3,40(sp)
    800011ae:	7a02                	ld	s4,32(sp)
    800011b0:	6ae2                	ld	s5,24(sp)
    800011b2:	6b42                	ld	s6,16(sp)
    800011b4:	6ba2                	ld	s7,8(sp)
    800011b6:	6c02                	ld	s8,0(sp)
    800011b8:	6161                	addi	sp,sp,80
    800011ba:	8082                	ret
  return 0;
    800011bc:	4501                	li	a0,0
    800011be:	b7dd                	j	800011a4 <mappages+0x8a>

00000000800011c0 <kvmmap>:
{
    800011c0:	1141                	addi	sp,sp,-16
    800011c2:	e406                	sd	ra,8(sp)
    800011c4:	e022                	sd	s0,0(sp)
    800011c6:	0800                	addi	s0,sp,16
    800011c8:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800011ca:	86b2                	mv	a3,a2
    800011cc:	863e                	mv	a2,a5
    800011ce:	00000097          	auipc	ra,0x0
    800011d2:	f4c080e7          	jalr	-180(ra) # 8000111a <mappages>
    800011d6:	e509                	bnez	a0,800011e0 <kvmmap+0x20>
}
    800011d8:	60a2                	ld	ra,8(sp)
    800011da:	6402                	ld	s0,0(sp)
    800011dc:	0141                	addi	sp,sp,16
    800011de:	8082                	ret
    panic("kvmmap");
    800011e0:	00007517          	auipc	a0,0x7
    800011e4:	ef850513          	addi	a0,a0,-264 # 800080d8 <etext+0xd8>
    800011e8:	fffff097          	auipc	ra,0xfffff
    800011ec:	378080e7          	jalr	888(ra) # 80000560 <panic>

00000000800011f0 <kvmmake>:
{
    800011f0:	1101                	addi	sp,sp,-32
    800011f2:	ec06                	sd	ra,24(sp)
    800011f4:	e822                	sd	s0,16(sp)
    800011f6:	e426                	sd	s1,8(sp)
    800011f8:	e04a                	sd	s2,0(sp)
    800011fa:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800011fc:	00000097          	auipc	ra,0x0
    80001200:	94e080e7          	jalr	-1714(ra) # 80000b4a <kalloc>
    80001204:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001206:	6605                	lui	a2,0x1
    80001208:	4581                	li	a1,0
    8000120a:	00000097          	auipc	ra,0x0
    8000120e:	b2c080e7          	jalr	-1236(ra) # 80000d36 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001212:	4719                	li	a4,6
    80001214:	6685                	lui	a3,0x1
    80001216:	10000637          	lui	a2,0x10000
    8000121a:	85b2                	mv	a1,a2
    8000121c:	8526                	mv	a0,s1
    8000121e:	00000097          	auipc	ra,0x0
    80001222:	fa2080e7          	jalr	-94(ra) # 800011c0 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001226:	4719                	li	a4,6
    80001228:	6685                	lui	a3,0x1
    8000122a:	10001637          	lui	a2,0x10001
    8000122e:	85b2                	mv	a1,a2
    80001230:	8526                	mv	a0,s1
    80001232:	00000097          	auipc	ra,0x0
    80001236:	f8e080e7          	jalr	-114(ra) # 800011c0 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    8000123a:	4719                	li	a4,6
    8000123c:	004006b7          	lui	a3,0x400
    80001240:	0c000637          	lui	a2,0xc000
    80001244:	85b2                	mv	a1,a2
    80001246:	8526                	mv	a0,s1
    80001248:	00000097          	auipc	ra,0x0
    8000124c:	f78080e7          	jalr	-136(ra) # 800011c0 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    80001250:	00007917          	auipc	s2,0x7
    80001254:	db090913          	addi	s2,s2,-592 # 80008000 <etext>
    80001258:	4729                	li	a4,10
    8000125a:	80007697          	auipc	a3,0x80007
    8000125e:	da668693          	addi	a3,a3,-602 # 8000 <_entry-0x7fff8000>
    80001262:	4605                	li	a2,1
    80001264:	067e                	slli	a2,a2,0x1f
    80001266:	85b2                	mv	a1,a2
    80001268:	8526                	mv	a0,s1
    8000126a:	00000097          	auipc	ra,0x0
    8000126e:	f56080e7          	jalr	-170(ra) # 800011c0 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    80001272:	4719                	li	a4,6
    80001274:	46c5                	li	a3,17
    80001276:	06ee                	slli	a3,a3,0x1b
    80001278:	412686b3          	sub	a3,a3,s2
    8000127c:	864a                	mv	a2,s2
    8000127e:	85ca                	mv	a1,s2
    80001280:	8526                	mv	a0,s1
    80001282:	00000097          	auipc	ra,0x0
    80001286:	f3e080e7          	jalr	-194(ra) # 800011c0 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000128a:	4729                	li	a4,10
    8000128c:	6685                	lui	a3,0x1
    8000128e:	00006617          	auipc	a2,0x6
    80001292:	d7260613          	addi	a2,a2,-654 # 80007000 <_trampoline>
    80001296:	040005b7          	lui	a1,0x4000
    8000129a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000129c:	05b2                	slli	a1,a1,0xc
    8000129e:	8526                	mv	a0,s1
    800012a0:	00000097          	auipc	ra,0x0
    800012a4:	f20080e7          	jalr	-224(ra) # 800011c0 <kvmmap>
  proc_mapstacks(kpgtbl);
    800012a8:	8526                	mv	a0,s1
    800012aa:	00000097          	auipc	ra,0x0
    800012ae:	624080e7          	jalr	1572(ra) # 800018ce <proc_mapstacks>
}
    800012b2:	8526                	mv	a0,s1
    800012b4:	60e2                	ld	ra,24(sp)
    800012b6:	6442                	ld	s0,16(sp)
    800012b8:	64a2                	ld	s1,8(sp)
    800012ba:	6902                	ld	s2,0(sp)
    800012bc:	6105                	addi	sp,sp,32
    800012be:	8082                	ret

00000000800012c0 <kvminit>:
{
    800012c0:	1141                	addi	sp,sp,-16
    800012c2:	e406                	sd	ra,8(sp)
    800012c4:	e022                	sd	s0,0(sp)
    800012c6:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800012c8:	00000097          	auipc	ra,0x0
    800012cc:	f28080e7          	jalr	-216(ra) # 800011f0 <kvmmake>
    800012d0:	00007797          	auipc	a5,0x7
    800012d4:	5ea7b023          	sd	a0,1504(a5) # 800088b0 <kernel_pagetable>
}
    800012d8:	60a2                	ld	ra,8(sp)
    800012da:	6402                	ld	s0,0(sp)
    800012dc:	0141                	addi	sp,sp,16
    800012de:	8082                	ret

00000000800012e0 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800012e0:	715d                	addi	sp,sp,-80
    800012e2:	e486                	sd	ra,72(sp)
    800012e4:	e0a2                	sd	s0,64(sp)
    800012e6:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800012e8:	03459793          	slli	a5,a1,0x34
    800012ec:	e39d                	bnez	a5,80001312 <uvmunmap+0x32>
    800012ee:	f84a                	sd	s2,48(sp)
    800012f0:	f44e                	sd	s3,40(sp)
    800012f2:	f052                	sd	s4,32(sp)
    800012f4:	ec56                	sd	s5,24(sp)
    800012f6:	e85a                	sd	s6,16(sp)
    800012f8:	e45e                	sd	s7,8(sp)
    800012fa:	8a2a                	mv	s4,a0
    800012fc:	892e                	mv	s2,a1
    800012fe:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001300:	0632                	slli	a2,a2,0xc
    80001302:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    80001306:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001308:	6b05                	lui	s6,0x1
    8000130a:	0935fb63          	bgeu	a1,s3,800013a0 <uvmunmap+0xc0>
    8000130e:	fc26                	sd	s1,56(sp)
    80001310:	a8a9                	j	8000136a <uvmunmap+0x8a>
    80001312:	fc26                	sd	s1,56(sp)
    80001314:	f84a                	sd	s2,48(sp)
    80001316:	f44e                	sd	s3,40(sp)
    80001318:	f052                	sd	s4,32(sp)
    8000131a:	ec56                	sd	s5,24(sp)
    8000131c:	e85a                	sd	s6,16(sp)
    8000131e:	e45e                	sd	s7,8(sp)
    panic("uvmunmap: not aligned");
    80001320:	00007517          	auipc	a0,0x7
    80001324:	dc050513          	addi	a0,a0,-576 # 800080e0 <etext+0xe0>
    80001328:	fffff097          	auipc	ra,0xfffff
    8000132c:	238080e7          	jalr	568(ra) # 80000560 <panic>
      panic("uvmunmap: walk");
    80001330:	00007517          	auipc	a0,0x7
    80001334:	dc850513          	addi	a0,a0,-568 # 800080f8 <etext+0xf8>
    80001338:	fffff097          	auipc	ra,0xfffff
    8000133c:	228080e7          	jalr	552(ra) # 80000560 <panic>
      panic("uvmunmap: not mapped");
    80001340:	00007517          	auipc	a0,0x7
    80001344:	dc850513          	addi	a0,a0,-568 # 80008108 <etext+0x108>
    80001348:	fffff097          	auipc	ra,0xfffff
    8000134c:	218080e7          	jalr	536(ra) # 80000560 <panic>
      panic("uvmunmap: not a leaf");
    80001350:	00007517          	auipc	a0,0x7
    80001354:	dd050513          	addi	a0,a0,-560 # 80008120 <etext+0x120>
    80001358:	fffff097          	auipc	ra,0xfffff
    8000135c:	208080e7          	jalr	520(ra) # 80000560 <panic>
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    80001360:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001364:	995a                	add	s2,s2,s6
    80001366:	03397c63          	bgeu	s2,s3,8000139e <uvmunmap+0xbe>
    if((pte = walk(pagetable, a, 0)) == 0)
    8000136a:	4601                	li	a2,0
    8000136c:	85ca                	mv	a1,s2
    8000136e:	8552                	mv	a0,s4
    80001370:	00000097          	auipc	ra,0x0
    80001374:	cc2080e7          	jalr	-830(ra) # 80001032 <walk>
    80001378:	84aa                	mv	s1,a0
    8000137a:	d95d                	beqz	a0,80001330 <uvmunmap+0x50>
    if((*pte & PTE_V) == 0)
    8000137c:	6108                	ld	a0,0(a0)
    8000137e:	00157793          	andi	a5,a0,1
    80001382:	dfdd                	beqz	a5,80001340 <uvmunmap+0x60>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001384:	3ff57793          	andi	a5,a0,1023
    80001388:	fd7784e3          	beq	a5,s7,80001350 <uvmunmap+0x70>
    if(do_free){
    8000138c:	fc0a8ae3          	beqz	s5,80001360 <uvmunmap+0x80>
      uint64 pa = PTE2PA(*pte);
    80001390:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    80001392:	0532                	slli	a0,a0,0xc
    80001394:	fffff097          	auipc	ra,0xfffff
    80001398:	6b8080e7          	jalr	1720(ra) # 80000a4c <kfree>
    8000139c:	b7d1                	j	80001360 <uvmunmap+0x80>
    8000139e:	74e2                	ld	s1,56(sp)
    800013a0:	7942                	ld	s2,48(sp)
    800013a2:	79a2                	ld	s3,40(sp)
    800013a4:	7a02                	ld	s4,32(sp)
    800013a6:	6ae2                	ld	s5,24(sp)
    800013a8:	6b42                	ld	s6,16(sp)
    800013aa:	6ba2                	ld	s7,8(sp)
  }
}
    800013ac:	60a6                	ld	ra,72(sp)
    800013ae:	6406                	ld	s0,64(sp)
    800013b0:	6161                	addi	sp,sp,80
    800013b2:	8082                	ret

00000000800013b4 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800013b4:	1101                	addi	sp,sp,-32
    800013b6:	ec06                	sd	ra,24(sp)
    800013b8:	e822                	sd	s0,16(sp)
    800013ba:	e426                	sd	s1,8(sp)
    800013bc:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    800013be:	fffff097          	auipc	ra,0xfffff
    800013c2:	78c080e7          	jalr	1932(ra) # 80000b4a <kalloc>
    800013c6:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800013c8:	c519                	beqz	a0,800013d6 <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800013ca:	6605                	lui	a2,0x1
    800013cc:	4581                	li	a1,0
    800013ce:	00000097          	auipc	ra,0x0
    800013d2:	968080e7          	jalr	-1688(ra) # 80000d36 <memset>
  return pagetable;
}
    800013d6:	8526                	mv	a0,s1
    800013d8:	60e2                	ld	ra,24(sp)
    800013da:	6442                	ld	s0,16(sp)
    800013dc:	64a2                	ld	s1,8(sp)
    800013de:	6105                	addi	sp,sp,32
    800013e0:	8082                	ret

00000000800013e2 <uvmfirst>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvmfirst(pagetable_t pagetable, uchar *src, uint sz)
{
    800013e2:	7179                	addi	sp,sp,-48
    800013e4:	f406                	sd	ra,40(sp)
    800013e6:	f022                	sd	s0,32(sp)
    800013e8:	ec26                	sd	s1,24(sp)
    800013ea:	e84a                	sd	s2,16(sp)
    800013ec:	e44e                	sd	s3,8(sp)
    800013ee:	e052                	sd	s4,0(sp)
    800013f0:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    800013f2:	6785                	lui	a5,0x1
    800013f4:	04f67863          	bgeu	a2,a5,80001444 <uvmfirst+0x62>
    800013f8:	8a2a                	mv	s4,a0
    800013fa:	89ae                	mv	s3,a1
    800013fc:	84b2                	mv	s1,a2
    panic("uvmfirst: more than a page");
  mem = kalloc();
    800013fe:	fffff097          	auipc	ra,0xfffff
    80001402:	74c080e7          	jalr	1868(ra) # 80000b4a <kalloc>
    80001406:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    80001408:	6605                	lui	a2,0x1
    8000140a:	4581                	li	a1,0
    8000140c:	00000097          	auipc	ra,0x0
    80001410:	92a080e7          	jalr	-1750(ra) # 80000d36 <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    80001414:	4779                	li	a4,30
    80001416:	86ca                	mv	a3,s2
    80001418:	6605                	lui	a2,0x1
    8000141a:	4581                	li	a1,0
    8000141c:	8552                	mv	a0,s4
    8000141e:	00000097          	auipc	ra,0x0
    80001422:	cfc080e7          	jalr	-772(ra) # 8000111a <mappages>
  memmove(mem, src, sz);
    80001426:	8626                	mv	a2,s1
    80001428:	85ce                	mv	a1,s3
    8000142a:	854a                	mv	a0,s2
    8000142c:	00000097          	auipc	ra,0x0
    80001430:	96e080e7          	jalr	-1682(ra) # 80000d9a <memmove>
}
    80001434:	70a2                	ld	ra,40(sp)
    80001436:	7402                	ld	s0,32(sp)
    80001438:	64e2                	ld	s1,24(sp)
    8000143a:	6942                	ld	s2,16(sp)
    8000143c:	69a2                	ld	s3,8(sp)
    8000143e:	6a02                	ld	s4,0(sp)
    80001440:	6145                	addi	sp,sp,48
    80001442:	8082                	ret
    panic("uvmfirst: more than a page");
    80001444:	00007517          	auipc	a0,0x7
    80001448:	cf450513          	addi	a0,a0,-780 # 80008138 <etext+0x138>
    8000144c:	fffff097          	auipc	ra,0xfffff
    80001450:	114080e7          	jalr	276(ra) # 80000560 <panic>

0000000080001454 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001454:	1101                	addi	sp,sp,-32
    80001456:	ec06                	sd	ra,24(sp)
    80001458:	e822                	sd	s0,16(sp)
    8000145a:	e426                	sd	s1,8(sp)
    8000145c:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    8000145e:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    80001460:	00b67d63          	bgeu	a2,a1,8000147a <uvmdealloc+0x26>
    80001464:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    80001466:	6785                	lui	a5,0x1
    80001468:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000146a:	00f60733          	add	a4,a2,a5
    8000146e:	76fd                	lui	a3,0xfffff
    80001470:	8f75                	and	a4,a4,a3
    80001472:	97ae                	add	a5,a5,a1
    80001474:	8ff5                	and	a5,a5,a3
    80001476:	00f76863          	bltu	a4,a5,80001486 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    8000147a:	8526                	mv	a0,s1
    8000147c:	60e2                	ld	ra,24(sp)
    8000147e:	6442                	ld	s0,16(sp)
    80001480:	64a2                	ld	s1,8(sp)
    80001482:	6105                	addi	sp,sp,32
    80001484:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001486:	8f99                	sub	a5,a5,a4
    80001488:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000148a:	4685                	li	a3,1
    8000148c:	0007861b          	sext.w	a2,a5
    80001490:	85ba                	mv	a1,a4
    80001492:	00000097          	auipc	ra,0x0
    80001496:	e4e080e7          	jalr	-434(ra) # 800012e0 <uvmunmap>
    8000149a:	b7c5                	j	8000147a <uvmdealloc+0x26>

000000008000149c <uvmalloc>:
  if(newsz < oldsz)
    8000149c:	0ab66f63          	bltu	a2,a1,8000155a <uvmalloc+0xbe>
{
    800014a0:	715d                	addi	sp,sp,-80
    800014a2:	e486                	sd	ra,72(sp)
    800014a4:	e0a2                	sd	s0,64(sp)
    800014a6:	f052                	sd	s4,32(sp)
    800014a8:	ec56                	sd	s5,24(sp)
    800014aa:	e85a                	sd	s6,16(sp)
    800014ac:	0880                	addi	s0,sp,80
    800014ae:	8b2a                	mv	s6,a0
    800014b0:	8ab2                	mv	s5,a2
  oldsz = PGROUNDUP(oldsz);
    800014b2:	6785                	lui	a5,0x1
    800014b4:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800014b6:	95be                	add	a1,a1,a5
    800014b8:	77fd                	lui	a5,0xfffff
    800014ba:	00f5fa33          	and	s4,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    800014be:	0aca7063          	bgeu	s4,a2,8000155e <uvmalloc+0xc2>
    800014c2:	fc26                	sd	s1,56(sp)
    800014c4:	f84a                	sd	s2,48(sp)
    800014c6:	f44e                	sd	s3,40(sp)
    800014c8:	e45e                	sd	s7,8(sp)
    800014ca:	8952                	mv	s2,s4
    memset(mem, 0, PGSIZE);
    800014cc:	6985                	lui	s3,0x1
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800014ce:	0126eb93          	ori	s7,a3,18
    mem = kalloc();
    800014d2:	fffff097          	auipc	ra,0xfffff
    800014d6:	678080e7          	jalr	1656(ra) # 80000b4a <kalloc>
    800014da:	84aa                	mv	s1,a0
    if(mem == 0){
    800014dc:	c915                	beqz	a0,80001510 <uvmalloc+0x74>
    memset(mem, 0, PGSIZE);
    800014de:	864e                	mv	a2,s3
    800014e0:	4581                	li	a1,0
    800014e2:	00000097          	auipc	ra,0x0
    800014e6:	854080e7          	jalr	-1964(ra) # 80000d36 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800014ea:	875e                	mv	a4,s7
    800014ec:	86a6                	mv	a3,s1
    800014ee:	864e                	mv	a2,s3
    800014f0:	85ca                	mv	a1,s2
    800014f2:	855a                	mv	a0,s6
    800014f4:	00000097          	auipc	ra,0x0
    800014f8:	c26080e7          	jalr	-986(ra) # 8000111a <mappages>
    800014fc:	ed0d                	bnez	a0,80001536 <uvmalloc+0x9a>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800014fe:	994e                	add	s2,s2,s3
    80001500:	fd5969e3          	bltu	s2,s5,800014d2 <uvmalloc+0x36>
  return newsz;
    80001504:	8556                	mv	a0,s5
    80001506:	74e2                	ld	s1,56(sp)
    80001508:	7942                	ld	s2,48(sp)
    8000150a:	79a2                	ld	s3,40(sp)
    8000150c:	6ba2                	ld	s7,8(sp)
    8000150e:	a829                	j	80001528 <uvmalloc+0x8c>
      uvmdealloc(pagetable, a, oldsz);
    80001510:	8652                	mv	a2,s4
    80001512:	85ca                	mv	a1,s2
    80001514:	855a                	mv	a0,s6
    80001516:	00000097          	auipc	ra,0x0
    8000151a:	f3e080e7          	jalr	-194(ra) # 80001454 <uvmdealloc>
      return 0;
    8000151e:	4501                	li	a0,0
    80001520:	74e2                	ld	s1,56(sp)
    80001522:	7942                	ld	s2,48(sp)
    80001524:	79a2                	ld	s3,40(sp)
    80001526:	6ba2                	ld	s7,8(sp)
}
    80001528:	60a6                	ld	ra,72(sp)
    8000152a:	6406                	ld	s0,64(sp)
    8000152c:	7a02                	ld	s4,32(sp)
    8000152e:	6ae2                	ld	s5,24(sp)
    80001530:	6b42                	ld	s6,16(sp)
    80001532:	6161                	addi	sp,sp,80
    80001534:	8082                	ret
      kfree(mem);
    80001536:	8526                	mv	a0,s1
    80001538:	fffff097          	auipc	ra,0xfffff
    8000153c:	514080e7          	jalr	1300(ra) # 80000a4c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001540:	8652                	mv	a2,s4
    80001542:	85ca                	mv	a1,s2
    80001544:	855a                	mv	a0,s6
    80001546:	00000097          	auipc	ra,0x0
    8000154a:	f0e080e7          	jalr	-242(ra) # 80001454 <uvmdealloc>
      return 0;
    8000154e:	4501                	li	a0,0
    80001550:	74e2                	ld	s1,56(sp)
    80001552:	7942                	ld	s2,48(sp)
    80001554:	79a2                	ld	s3,40(sp)
    80001556:	6ba2                	ld	s7,8(sp)
    80001558:	bfc1                	j	80001528 <uvmalloc+0x8c>
    return oldsz;
    8000155a:	852e                	mv	a0,a1
}
    8000155c:	8082                	ret
  return newsz;
    8000155e:	8532                	mv	a0,a2
    80001560:	b7e1                	j	80001528 <uvmalloc+0x8c>

0000000080001562 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001562:	7179                	addi	sp,sp,-48
    80001564:	f406                	sd	ra,40(sp)
    80001566:	f022                	sd	s0,32(sp)
    80001568:	ec26                	sd	s1,24(sp)
    8000156a:	e84a                	sd	s2,16(sp)
    8000156c:	e44e                	sd	s3,8(sp)
    8000156e:	e052                	sd	s4,0(sp)
    80001570:	1800                	addi	s0,sp,48
    80001572:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    80001574:	84aa                	mv	s1,a0
    80001576:	6905                	lui	s2,0x1
    80001578:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    8000157a:	4985                	li	s3,1
    8000157c:	a829                	j	80001596 <freewalk+0x34>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    8000157e:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001580:	00c79513          	slli	a0,a5,0xc
    80001584:	00000097          	auipc	ra,0x0
    80001588:	fde080e7          	jalr	-34(ra) # 80001562 <freewalk>
      pagetable[i] = 0;
    8000158c:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    80001590:	04a1                	addi	s1,s1,8
    80001592:	03248163          	beq	s1,s2,800015b4 <freewalk+0x52>
    pte_t pte = pagetable[i];
    80001596:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001598:	00f7f713          	andi	a4,a5,15
    8000159c:	ff3701e3          	beq	a4,s3,8000157e <freewalk+0x1c>
    } else if(pte & PTE_V){
    800015a0:	8b85                	andi	a5,a5,1
    800015a2:	d7fd                	beqz	a5,80001590 <freewalk+0x2e>
      panic("freewalk: leaf");
    800015a4:	00007517          	auipc	a0,0x7
    800015a8:	bb450513          	addi	a0,a0,-1100 # 80008158 <etext+0x158>
    800015ac:	fffff097          	auipc	ra,0xfffff
    800015b0:	fb4080e7          	jalr	-76(ra) # 80000560 <panic>
    }
  }
  kfree((void*)pagetable);
    800015b4:	8552                	mv	a0,s4
    800015b6:	fffff097          	auipc	ra,0xfffff
    800015ba:	496080e7          	jalr	1174(ra) # 80000a4c <kfree>
}
    800015be:	70a2                	ld	ra,40(sp)
    800015c0:	7402                	ld	s0,32(sp)
    800015c2:	64e2                	ld	s1,24(sp)
    800015c4:	6942                	ld	s2,16(sp)
    800015c6:	69a2                	ld	s3,8(sp)
    800015c8:	6a02                	ld	s4,0(sp)
    800015ca:	6145                	addi	sp,sp,48
    800015cc:	8082                	ret

00000000800015ce <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800015ce:	1101                	addi	sp,sp,-32
    800015d0:	ec06                	sd	ra,24(sp)
    800015d2:	e822                	sd	s0,16(sp)
    800015d4:	e426                	sd	s1,8(sp)
    800015d6:	1000                	addi	s0,sp,32
    800015d8:	84aa                	mv	s1,a0
  if(sz > 0)
    800015da:	e999                	bnez	a1,800015f0 <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800015dc:	8526                	mv	a0,s1
    800015de:	00000097          	auipc	ra,0x0
    800015e2:	f84080e7          	jalr	-124(ra) # 80001562 <freewalk>
}
    800015e6:	60e2                	ld	ra,24(sp)
    800015e8:	6442                	ld	s0,16(sp)
    800015ea:	64a2                	ld	s1,8(sp)
    800015ec:	6105                	addi	sp,sp,32
    800015ee:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800015f0:	6785                	lui	a5,0x1
    800015f2:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800015f4:	95be                	add	a1,a1,a5
    800015f6:	4685                	li	a3,1
    800015f8:	00c5d613          	srli	a2,a1,0xc
    800015fc:	4581                	li	a1,0
    800015fe:	00000097          	auipc	ra,0x0
    80001602:	ce2080e7          	jalr	-798(ra) # 800012e0 <uvmunmap>
    80001606:	bfd9                	j	800015dc <uvmfree+0xe>

0000000080001608 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    80001608:	ca69                	beqz	a2,800016da <uvmcopy+0xd2>
{
    8000160a:	715d                	addi	sp,sp,-80
    8000160c:	e486                	sd	ra,72(sp)
    8000160e:	e0a2                	sd	s0,64(sp)
    80001610:	fc26                	sd	s1,56(sp)
    80001612:	f84a                	sd	s2,48(sp)
    80001614:	f44e                	sd	s3,40(sp)
    80001616:	f052                	sd	s4,32(sp)
    80001618:	ec56                	sd	s5,24(sp)
    8000161a:	e85a                	sd	s6,16(sp)
    8000161c:	e45e                	sd	s7,8(sp)
    8000161e:	e062                	sd	s8,0(sp)
    80001620:	0880                	addi	s0,sp,80
    80001622:	8baa                	mv	s7,a0
    80001624:	8b2e                	mv	s6,a1
    80001626:	8ab2                	mv	s5,a2
  for(i = 0; i < sz; i += PGSIZE){
    80001628:	4981                	li	s3,0
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    8000162a:	6a05                	lui	s4,0x1
    if((pte = walk(old, i, 0)) == 0)
    8000162c:	4601                	li	a2,0
    8000162e:	85ce                	mv	a1,s3
    80001630:	855e                	mv	a0,s7
    80001632:	00000097          	auipc	ra,0x0
    80001636:	a00080e7          	jalr	-1536(ra) # 80001032 <walk>
    8000163a:	c529                	beqz	a0,80001684 <uvmcopy+0x7c>
    if((*pte & PTE_V) == 0)
    8000163c:	6118                	ld	a4,0(a0)
    8000163e:	00177793          	andi	a5,a4,1
    80001642:	cba9                	beqz	a5,80001694 <uvmcopy+0x8c>
    pa = PTE2PA(*pte);
    80001644:	00a75593          	srli	a1,a4,0xa
    80001648:	00c59c13          	slli	s8,a1,0xc
    flags = PTE_FLAGS(*pte);
    8000164c:	3ff77493          	andi	s1,a4,1023
    if((mem = kalloc()) == 0)
    80001650:	fffff097          	auipc	ra,0xfffff
    80001654:	4fa080e7          	jalr	1274(ra) # 80000b4a <kalloc>
    80001658:	892a                	mv	s2,a0
    8000165a:	c931                	beqz	a0,800016ae <uvmcopy+0xa6>
    memmove(mem, (char*)pa, PGSIZE);
    8000165c:	8652                	mv	a2,s4
    8000165e:	85e2                	mv	a1,s8
    80001660:	fffff097          	auipc	ra,0xfffff
    80001664:	73a080e7          	jalr	1850(ra) # 80000d9a <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001668:	8726                	mv	a4,s1
    8000166a:	86ca                	mv	a3,s2
    8000166c:	8652                	mv	a2,s4
    8000166e:	85ce                	mv	a1,s3
    80001670:	855a                	mv	a0,s6
    80001672:	00000097          	auipc	ra,0x0
    80001676:	aa8080e7          	jalr	-1368(ra) # 8000111a <mappages>
    8000167a:	e50d                	bnez	a0,800016a4 <uvmcopy+0x9c>
  for(i = 0; i < sz; i += PGSIZE){
    8000167c:	99d2                	add	s3,s3,s4
    8000167e:	fb59e7e3          	bltu	s3,s5,8000162c <uvmcopy+0x24>
    80001682:	a081                	j	800016c2 <uvmcopy+0xba>
      panic("uvmcopy: pte should exist");
    80001684:	00007517          	auipc	a0,0x7
    80001688:	ae450513          	addi	a0,a0,-1308 # 80008168 <etext+0x168>
    8000168c:	fffff097          	auipc	ra,0xfffff
    80001690:	ed4080e7          	jalr	-300(ra) # 80000560 <panic>
      panic("uvmcopy: page not present");
    80001694:	00007517          	auipc	a0,0x7
    80001698:	af450513          	addi	a0,a0,-1292 # 80008188 <etext+0x188>
    8000169c:	fffff097          	auipc	ra,0xfffff
    800016a0:	ec4080e7          	jalr	-316(ra) # 80000560 <panic>
      kfree(mem);
    800016a4:	854a                	mv	a0,s2
    800016a6:	fffff097          	auipc	ra,0xfffff
    800016aa:	3a6080e7          	jalr	934(ra) # 80000a4c <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800016ae:	4685                	li	a3,1
    800016b0:	00c9d613          	srli	a2,s3,0xc
    800016b4:	4581                	li	a1,0
    800016b6:	855a                	mv	a0,s6
    800016b8:	00000097          	auipc	ra,0x0
    800016bc:	c28080e7          	jalr	-984(ra) # 800012e0 <uvmunmap>
  return -1;
    800016c0:	557d                	li	a0,-1
}
    800016c2:	60a6                	ld	ra,72(sp)
    800016c4:	6406                	ld	s0,64(sp)
    800016c6:	74e2                	ld	s1,56(sp)
    800016c8:	7942                	ld	s2,48(sp)
    800016ca:	79a2                	ld	s3,40(sp)
    800016cc:	7a02                	ld	s4,32(sp)
    800016ce:	6ae2                	ld	s5,24(sp)
    800016d0:	6b42                	ld	s6,16(sp)
    800016d2:	6ba2                	ld	s7,8(sp)
    800016d4:	6c02                	ld	s8,0(sp)
    800016d6:	6161                	addi	sp,sp,80
    800016d8:	8082                	ret
  return 0;
    800016da:	4501                	li	a0,0
}
    800016dc:	8082                	ret

00000000800016de <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800016de:	1141                	addi	sp,sp,-16
    800016e0:	e406                	sd	ra,8(sp)
    800016e2:	e022                	sd	s0,0(sp)
    800016e4:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800016e6:	4601                	li	a2,0
    800016e8:	00000097          	auipc	ra,0x0
    800016ec:	94a080e7          	jalr	-1718(ra) # 80001032 <walk>
  if(pte == 0)
    800016f0:	c901                	beqz	a0,80001700 <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800016f2:	611c                	ld	a5,0(a0)
    800016f4:	9bbd                	andi	a5,a5,-17
    800016f6:	e11c                	sd	a5,0(a0)
}
    800016f8:	60a2                	ld	ra,8(sp)
    800016fa:	6402                	ld	s0,0(sp)
    800016fc:	0141                	addi	sp,sp,16
    800016fe:	8082                	ret
    panic("uvmclear");
    80001700:	00007517          	auipc	a0,0x7
    80001704:	aa850513          	addi	a0,a0,-1368 # 800081a8 <etext+0x1a8>
    80001708:	fffff097          	auipc	ra,0xfffff
    8000170c:	e58080e7          	jalr	-424(ra) # 80000560 <panic>

0000000080001710 <copyout>:
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    80001710:	c6bd                	beqz	a3,8000177e <copyout+0x6e>
{
    80001712:	715d                	addi	sp,sp,-80
    80001714:	e486                	sd	ra,72(sp)
    80001716:	e0a2                	sd	s0,64(sp)
    80001718:	fc26                	sd	s1,56(sp)
    8000171a:	f84a                	sd	s2,48(sp)
    8000171c:	f44e                	sd	s3,40(sp)
    8000171e:	f052                	sd	s4,32(sp)
    80001720:	ec56                	sd	s5,24(sp)
    80001722:	e85a                	sd	s6,16(sp)
    80001724:	e45e                	sd	s7,8(sp)
    80001726:	e062                	sd	s8,0(sp)
    80001728:	0880                	addi	s0,sp,80
    8000172a:	8b2a                	mv	s6,a0
    8000172c:	8c2e                	mv	s8,a1
    8000172e:	8a32                	mv	s4,a2
    80001730:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001732:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80001734:	6a85                	lui	s5,0x1
    80001736:	a015                	j	8000175a <copyout+0x4a>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001738:	9562                	add	a0,a0,s8
    8000173a:	0004861b          	sext.w	a2,s1
    8000173e:	85d2                	mv	a1,s4
    80001740:	41250533          	sub	a0,a0,s2
    80001744:	fffff097          	auipc	ra,0xfffff
    80001748:	656080e7          	jalr	1622(ra) # 80000d9a <memmove>

    len -= n;
    8000174c:	409989b3          	sub	s3,s3,s1
    src += n;
    80001750:	9a26                	add	s4,s4,s1
    dstva = va0 + PGSIZE;
    80001752:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001756:	02098263          	beqz	s3,8000177a <copyout+0x6a>
    va0 = PGROUNDDOWN(dstva);
    8000175a:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    8000175e:	85ca                	mv	a1,s2
    80001760:	855a                	mv	a0,s6
    80001762:	00000097          	auipc	ra,0x0
    80001766:	976080e7          	jalr	-1674(ra) # 800010d8 <walkaddr>
    if(pa0 == 0)
    8000176a:	cd01                	beqz	a0,80001782 <copyout+0x72>
    n = PGSIZE - (dstva - va0);
    8000176c:	418904b3          	sub	s1,s2,s8
    80001770:	94d6                	add	s1,s1,s5
    if(n > len)
    80001772:	fc99f3e3          	bgeu	s3,s1,80001738 <copyout+0x28>
    80001776:	84ce                	mv	s1,s3
    80001778:	b7c1                	j	80001738 <copyout+0x28>
  }
  return 0;
    8000177a:	4501                	li	a0,0
    8000177c:	a021                	j	80001784 <copyout+0x74>
    8000177e:	4501                	li	a0,0
}
    80001780:	8082                	ret
      return -1;
    80001782:	557d                	li	a0,-1
}
    80001784:	60a6                	ld	ra,72(sp)
    80001786:	6406                	ld	s0,64(sp)
    80001788:	74e2                	ld	s1,56(sp)
    8000178a:	7942                	ld	s2,48(sp)
    8000178c:	79a2                	ld	s3,40(sp)
    8000178e:	7a02                	ld	s4,32(sp)
    80001790:	6ae2                	ld	s5,24(sp)
    80001792:	6b42                	ld	s6,16(sp)
    80001794:	6ba2                	ld	s7,8(sp)
    80001796:	6c02                	ld	s8,0(sp)
    80001798:	6161                	addi	sp,sp,80
    8000179a:	8082                	ret

000000008000179c <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    8000179c:	caa5                	beqz	a3,8000180c <copyin+0x70>
{
    8000179e:	715d                	addi	sp,sp,-80
    800017a0:	e486                	sd	ra,72(sp)
    800017a2:	e0a2                	sd	s0,64(sp)
    800017a4:	fc26                	sd	s1,56(sp)
    800017a6:	f84a                	sd	s2,48(sp)
    800017a8:	f44e                	sd	s3,40(sp)
    800017aa:	f052                	sd	s4,32(sp)
    800017ac:	ec56                	sd	s5,24(sp)
    800017ae:	e85a                	sd	s6,16(sp)
    800017b0:	e45e                	sd	s7,8(sp)
    800017b2:	e062                	sd	s8,0(sp)
    800017b4:	0880                	addi	s0,sp,80
    800017b6:	8b2a                	mv	s6,a0
    800017b8:	8a2e                	mv	s4,a1
    800017ba:	8c32                	mv	s8,a2
    800017bc:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    800017be:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800017c0:	6a85                	lui	s5,0x1
    800017c2:	a01d                	j	800017e8 <copyin+0x4c>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800017c4:	018505b3          	add	a1,a0,s8
    800017c8:	0004861b          	sext.w	a2,s1
    800017cc:	412585b3          	sub	a1,a1,s2
    800017d0:	8552                	mv	a0,s4
    800017d2:	fffff097          	auipc	ra,0xfffff
    800017d6:	5c8080e7          	jalr	1480(ra) # 80000d9a <memmove>

    len -= n;
    800017da:	409989b3          	sub	s3,s3,s1
    dst += n;
    800017de:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    800017e0:	01590c33          	add	s8,s2,s5
  while(len > 0){
    800017e4:	02098263          	beqz	s3,80001808 <copyin+0x6c>
    va0 = PGROUNDDOWN(srcva);
    800017e8:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    800017ec:	85ca                	mv	a1,s2
    800017ee:	855a                	mv	a0,s6
    800017f0:	00000097          	auipc	ra,0x0
    800017f4:	8e8080e7          	jalr	-1816(ra) # 800010d8 <walkaddr>
    if(pa0 == 0)
    800017f8:	cd01                	beqz	a0,80001810 <copyin+0x74>
    n = PGSIZE - (srcva - va0);
    800017fa:	418904b3          	sub	s1,s2,s8
    800017fe:	94d6                	add	s1,s1,s5
    if(n > len)
    80001800:	fc99f2e3          	bgeu	s3,s1,800017c4 <copyin+0x28>
    80001804:	84ce                	mv	s1,s3
    80001806:	bf7d                	j	800017c4 <copyin+0x28>
  }
  return 0;
    80001808:	4501                	li	a0,0
    8000180a:	a021                	j	80001812 <copyin+0x76>
    8000180c:	4501                	li	a0,0
}
    8000180e:	8082                	ret
      return -1;
    80001810:	557d                	li	a0,-1
}
    80001812:	60a6                	ld	ra,72(sp)
    80001814:	6406                	ld	s0,64(sp)
    80001816:	74e2                	ld	s1,56(sp)
    80001818:	7942                	ld	s2,48(sp)
    8000181a:	79a2                	ld	s3,40(sp)
    8000181c:	7a02                	ld	s4,32(sp)
    8000181e:	6ae2                	ld	s5,24(sp)
    80001820:	6b42                	ld	s6,16(sp)
    80001822:	6ba2                	ld	s7,8(sp)
    80001824:	6c02                	ld	s8,0(sp)
    80001826:	6161                	addi	sp,sp,80
    80001828:	8082                	ret

000000008000182a <copyinstr>:
// Copy bytes to dst from virtual address srcva in a given page table,
// until a '\0', or max.
// Return 0 on success, -1 on error.
int
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
    8000182a:	715d                	addi	sp,sp,-80
    8000182c:	e486                	sd	ra,72(sp)
    8000182e:	e0a2                	sd	s0,64(sp)
    80001830:	fc26                	sd	s1,56(sp)
    80001832:	f84a                	sd	s2,48(sp)
    80001834:	f44e                	sd	s3,40(sp)
    80001836:	f052                	sd	s4,32(sp)
    80001838:	ec56                	sd	s5,24(sp)
    8000183a:	e85a                	sd	s6,16(sp)
    8000183c:	e45e                	sd	s7,8(sp)
    8000183e:	0880                	addi	s0,sp,80
    80001840:	8aaa                	mv	s5,a0
    80001842:	89ae                	mv	s3,a1
    80001844:	8bb2                	mv	s7,a2
    80001846:	84b6                	mv	s1,a3
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    va0 = PGROUNDDOWN(srcva);
    80001848:	7b7d                	lui	s6,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000184a:	6a05                	lui	s4,0x1
    8000184c:	a02d                	j	80001876 <copyinstr+0x4c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    8000184e:	00078023          	sb	zero,0(a5)
    80001852:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001854:	0017c793          	xori	a5,a5,1
    80001858:	40f0053b          	negw	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    8000185c:	60a6                	ld	ra,72(sp)
    8000185e:	6406                	ld	s0,64(sp)
    80001860:	74e2                	ld	s1,56(sp)
    80001862:	7942                	ld	s2,48(sp)
    80001864:	79a2                	ld	s3,40(sp)
    80001866:	7a02                	ld	s4,32(sp)
    80001868:	6ae2                	ld	s5,24(sp)
    8000186a:	6b42                	ld	s6,16(sp)
    8000186c:	6ba2                	ld	s7,8(sp)
    8000186e:	6161                	addi	sp,sp,80
    80001870:	8082                	ret
    srcva = va0 + PGSIZE;
    80001872:	01490bb3          	add	s7,s2,s4
  while(got_null == 0 && max > 0){
    80001876:	c8a1                	beqz	s1,800018c6 <copyinstr+0x9c>
    va0 = PGROUNDDOWN(srcva);
    80001878:	016bf933          	and	s2,s7,s6
    pa0 = walkaddr(pagetable, va0);
    8000187c:	85ca                	mv	a1,s2
    8000187e:	8556                	mv	a0,s5
    80001880:	00000097          	auipc	ra,0x0
    80001884:	858080e7          	jalr	-1960(ra) # 800010d8 <walkaddr>
    if(pa0 == 0)
    80001888:	c129                	beqz	a0,800018ca <copyinstr+0xa0>
    n = PGSIZE - (srcva - va0);
    8000188a:	41790633          	sub	a2,s2,s7
    8000188e:	9652                	add	a2,a2,s4
    if(n > max)
    80001890:	00c4f363          	bgeu	s1,a2,80001896 <copyinstr+0x6c>
    80001894:	8626                	mv	a2,s1
    char *p = (char *) (pa0 + (srcva - va0));
    80001896:	412b8bb3          	sub	s7,s7,s2
    8000189a:	9baa                	add	s7,s7,a0
    while(n > 0){
    8000189c:	da79                	beqz	a2,80001872 <copyinstr+0x48>
    8000189e:	87ce                	mv	a5,s3
      if(*p == '\0'){
    800018a0:	413b86b3          	sub	a3,s7,s3
    while(n > 0){
    800018a4:	964e                	add	a2,a2,s3
    800018a6:	85be                	mv	a1,a5
      if(*p == '\0'){
    800018a8:	00f68733          	add	a4,a3,a5
    800018ac:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7ffdd2c0>
    800018b0:	df59                	beqz	a4,8000184e <copyinstr+0x24>
        *dst = *p;
    800018b2:	00e78023          	sb	a4,0(a5)
      dst++;
    800018b6:	0785                	addi	a5,a5,1
    while(n > 0){
    800018b8:	fec797e3          	bne	a5,a2,800018a6 <copyinstr+0x7c>
    800018bc:	14fd                	addi	s1,s1,-1
    800018be:	94ce                	add	s1,s1,s3
      --max;
    800018c0:	8c8d                	sub	s1,s1,a1
    800018c2:	89be                	mv	s3,a5
    800018c4:	b77d                	j	80001872 <copyinstr+0x48>
    800018c6:	4781                	li	a5,0
    800018c8:	b771                	j	80001854 <copyinstr+0x2a>
      return -1;
    800018ca:	557d                	li	a0,-1
    800018cc:	bf41                	j	8000185c <copyinstr+0x32>

00000000800018ce <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800018ce:	715d                	addi	sp,sp,-80
    800018d0:	e486                	sd	ra,72(sp)
    800018d2:	e0a2                	sd	s0,64(sp)
    800018d4:	fc26                	sd	s1,56(sp)
    800018d6:	f84a                	sd	s2,48(sp)
    800018d8:	f44e                	sd	s3,40(sp)
    800018da:	f052                	sd	s4,32(sp)
    800018dc:	ec56                	sd	s5,24(sp)
    800018de:	e85a                	sd	s6,16(sp)
    800018e0:	e45e                	sd	s7,8(sp)
    800018e2:	e062                	sd	s8,0(sp)
    800018e4:	0880                	addi	s0,sp,80
    800018e6:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    800018e8:	0000f497          	auipc	s1,0xf
    800018ec:	67848493          	addi	s1,s1,1656 # 80010f60 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    800018f0:	8c26                	mv	s8,s1
    800018f2:	a4fa57b7          	lui	a5,0xa4fa5
    800018f6:	fa578793          	addi	a5,a5,-91 # ffffffffa4fa4fa5 <end+0xffffffff24f83265>
    800018fa:	4fa50937          	lui	s2,0x4fa50
    800018fe:	a5090913          	addi	s2,s2,-1456 # 4fa4fa50 <_entry-0x305b05b0>
    80001902:	1902                	slli	s2,s2,0x20
    80001904:	993e                	add	s2,s2,a5
    80001906:	040009b7          	lui	s3,0x4000
    8000190a:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    8000190c:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000190e:	4b99                	li	s7,6
    80001910:	6b05                	lui	s6,0x1
  for(p = proc; p < &proc[NPROC]; p++) {
    80001912:	00015a97          	auipc	s5,0x15
    80001916:	04ea8a93          	addi	s5,s5,78 # 80016960 <tickslock>
    char *pa = kalloc();
    8000191a:	fffff097          	auipc	ra,0xfffff
    8000191e:	230080e7          	jalr	560(ra) # 80000b4a <kalloc>
    80001922:	862a                	mv	a2,a0
    if(pa == 0)
    80001924:	c131                	beqz	a0,80001968 <proc_mapstacks+0x9a>
    uint64 va = KSTACK((int) (p - proc));
    80001926:	418485b3          	sub	a1,s1,s8
    8000192a:	858d                	srai	a1,a1,0x3
    8000192c:	032585b3          	mul	a1,a1,s2
    80001930:	2585                	addiw	a1,a1,1
    80001932:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001936:	875e                	mv	a4,s7
    80001938:	86da                	mv	a3,s6
    8000193a:	40b985b3          	sub	a1,s3,a1
    8000193e:	8552                	mv	a0,s4
    80001940:	00000097          	auipc	ra,0x0
    80001944:	880080e7          	jalr	-1920(ra) # 800011c0 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001948:	16848493          	addi	s1,s1,360
    8000194c:	fd5497e3          	bne	s1,s5,8000191a <proc_mapstacks+0x4c>
  }
}
    80001950:	60a6                	ld	ra,72(sp)
    80001952:	6406                	ld	s0,64(sp)
    80001954:	74e2                	ld	s1,56(sp)
    80001956:	7942                	ld	s2,48(sp)
    80001958:	79a2                	ld	s3,40(sp)
    8000195a:	7a02                	ld	s4,32(sp)
    8000195c:	6ae2                	ld	s5,24(sp)
    8000195e:	6b42                	ld	s6,16(sp)
    80001960:	6ba2                	ld	s7,8(sp)
    80001962:	6c02                	ld	s8,0(sp)
    80001964:	6161                	addi	sp,sp,80
    80001966:	8082                	ret
      panic("kalloc");
    80001968:	00007517          	auipc	a0,0x7
    8000196c:	85050513          	addi	a0,a0,-1968 # 800081b8 <etext+0x1b8>
    80001970:	fffff097          	auipc	ra,0xfffff
    80001974:	bf0080e7          	jalr	-1040(ra) # 80000560 <panic>

0000000080001978 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001978:	7139                	addi	sp,sp,-64
    8000197a:	fc06                	sd	ra,56(sp)
    8000197c:	f822                	sd	s0,48(sp)
    8000197e:	f426                	sd	s1,40(sp)
    80001980:	f04a                	sd	s2,32(sp)
    80001982:	ec4e                	sd	s3,24(sp)
    80001984:	e852                	sd	s4,16(sp)
    80001986:	e456                	sd	s5,8(sp)
    80001988:	e05a                	sd	s6,0(sp)
    8000198a:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    8000198c:	00007597          	auipc	a1,0x7
    80001990:	83458593          	addi	a1,a1,-1996 # 800081c0 <etext+0x1c0>
    80001994:	0000f517          	auipc	a0,0xf
    80001998:	19c50513          	addi	a0,a0,412 # 80010b30 <pid_lock>
    8000199c:	fffff097          	auipc	ra,0xfffff
    800019a0:	20e080e7          	jalr	526(ra) # 80000baa <initlock>
  initlock(&wait_lock, "wait_lock");
    800019a4:	00007597          	auipc	a1,0x7
    800019a8:	82458593          	addi	a1,a1,-2012 # 800081c8 <etext+0x1c8>
    800019ac:	0000f517          	auipc	a0,0xf
    800019b0:	19c50513          	addi	a0,a0,412 # 80010b48 <wait_lock>
    800019b4:	fffff097          	auipc	ra,0xfffff
    800019b8:	1f6080e7          	jalr	502(ra) # 80000baa <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    800019bc:	0000f497          	auipc	s1,0xf
    800019c0:	5a448493          	addi	s1,s1,1444 # 80010f60 <proc>
      initlock(&p->lock, "proc");
    800019c4:	00007b17          	auipc	s6,0x7
    800019c8:	814b0b13          	addi	s6,s6,-2028 # 800081d8 <etext+0x1d8>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    800019cc:	8aa6                	mv	s5,s1
    800019ce:	a4fa57b7          	lui	a5,0xa4fa5
    800019d2:	fa578793          	addi	a5,a5,-91 # ffffffffa4fa4fa5 <end+0xffffffff24f83265>
    800019d6:	4fa50937          	lui	s2,0x4fa50
    800019da:	a5090913          	addi	s2,s2,-1456 # 4fa4fa50 <_entry-0x305b05b0>
    800019de:	1902                	slli	s2,s2,0x20
    800019e0:	993e                	add	s2,s2,a5
    800019e2:	040009b7          	lui	s3,0x4000
    800019e6:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800019e8:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800019ea:	00015a17          	auipc	s4,0x15
    800019ee:	f76a0a13          	addi	s4,s4,-138 # 80016960 <tickslock>
      initlock(&p->lock, "proc");
    800019f2:	85da                	mv	a1,s6
    800019f4:	8526                	mv	a0,s1
    800019f6:	fffff097          	auipc	ra,0xfffff
    800019fa:	1b4080e7          	jalr	436(ra) # 80000baa <initlock>
      p->state = UNUSED;
    800019fe:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80001a02:	415487b3          	sub	a5,s1,s5
    80001a06:	878d                	srai	a5,a5,0x3
    80001a08:	032787b3          	mul	a5,a5,s2
    80001a0c:	2785                	addiw	a5,a5,1
    80001a0e:	00d7979b          	slliw	a5,a5,0xd
    80001a12:	40f987b3          	sub	a5,s3,a5
    80001a16:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a18:	16848493          	addi	s1,s1,360
    80001a1c:	fd449be3          	bne	s1,s4,800019f2 <procinit+0x7a>
  }
}
    80001a20:	70e2                	ld	ra,56(sp)
    80001a22:	7442                	ld	s0,48(sp)
    80001a24:	74a2                	ld	s1,40(sp)
    80001a26:	7902                	ld	s2,32(sp)
    80001a28:	69e2                	ld	s3,24(sp)
    80001a2a:	6a42                	ld	s4,16(sp)
    80001a2c:	6aa2                	ld	s5,8(sp)
    80001a2e:	6b02                	ld	s6,0(sp)
    80001a30:	6121                	addi	sp,sp,64
    80001a32:	8082                	ret

0000000080001a34 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001a34:	1141                	addi	sp,sp,-16
    80001a36:	e406                	sd	ra,8(sp)
    80001a38:	e022                	sd	s0,0(sp)
    80001a3a:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001a3c:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001a3e:	2501                	sext.w	a0,a0
    80001a40:	60a2                	ld	ra,8(sp)
    80001a42:	6402                	ld	s0,0(sp)
    80001a44:	0141                	addi	sp,sp,16
    80001a46:	8082                	ret

0000000080001a48 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001a48:	1141                	addi	sp,sp,-16
    80001a4a:	e406                	sd	ra,8(sp)
    80001a4c:	e022                	sd	s0,0(sp)
    80001a4e:	0800                	addi	s0,sp,16
    80001a50:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001a52:	2781                	sext.w	a5,a5
    80001a54:	079e                	slli	a5,a5,0x7
  return c;
}
    80001a56:	0000f517          	auipc	a0,0xf
    80001a5a:	10a50513          	addi	a0,a0,266 # 80010b60 <cpus>
    80001a5e:	953e                	add	a0,a0,a5
    80001a60:	60a2                	ld	ra,8(sp)
    80001a62:	6402                	ld	s0,0(sp)
    80001a64:	0141                	addi	sp,sp,16
    80001a66:	8082                	ret

0000000080001a68 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80001a68:	1101                	addi	sp,sp,-32
    80001a6a:	ec06                	sd	ra,24(sp)
    80001a6c:	e822                	sd	s0,16(sp)
    80001a6e:	e426                	sd	s1,8(sp)
    80001a70:	1000                	addi	s0,sp,32
  push_off();
    80001a72:	fffff097          	auipc	ra,0xfffff
    80001a76:	180080e7          	jalr	384(ra) # 80000bf2 <push_off>
    80001a7a:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001a7c:	2781                	sext.w	a5,a5
    80001a7e:	079e                	slli	a5,a5,0x7
    80001a80:	0000f717          	auipc	a4,0xf
    80001a84:	0b070713          	addi	a4,a4,176 # 80010b30 <pid_lock>
    80001a88:	97ba                	add	a5,a5,a4
    80001a8a:	7b84                	ld	s1,48(a5)
  pop_off();
    80001a8c:	fffff097          	auipc	ra,0xfffff
    80001a90:	206080e7          	jalr	518(ra) # 80000c92 <pop_off>
  return p;
}
    80001a94:	8526                	mv	a0,s1
    80001a96:	60e2                	ld	ra,24(sp)
    80001a98:	6442                	ld	s0,16(sp)
    80001a9a:	64a2                	ld	s1,8(sp)
    80001a9c:	6105                	addi	sp,sp,32
    80001a9e:	8082                	ret

0000000080001aa0 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001aa0:	1141                	addi	sp,sp,-16
    80001aa2:	e406                	sd	ra,8(sp)
    80001aa4:	e022                	sd	s0,0(sp)
    80001aa6:	0800                	addi	s0,sp,16
  static int first = 1;

  // Still holding p->lock from scheduler.
  release(&myproc()->lock);
    80001aa8:	00000097          	auipc	ra,0x0
    80001aac:	fc0080e7          	jalr	-64(ra) # 80001a68 <myproc>
    80001ab0:	fffff097          	auipc	ra,0xfffff
    80001ab4:	23e080e7          	jalr	574(ra) # 80000cee <release>

  if (first) {
    80001ab8:	00007797          	auipc	a5,0x7
    80001abc:	d887a783          	lw	a5,-632(a5) # 80008840 <first.1>
    80001ac0:	eb89                	bnez	a5,80001ad2 <forkret+0x32>
    // be run from main().
    first = 0;
    fsinit(ROOTDEV);
  }

  usertrapret();
    80001ac2:	00001097          	auipc	ra,0x1
    80001ac6:	c5c080e7          	jalr	-932(ra) # 8000271e <usertrapret>
}
    80001aca:	60a2                	ld	ra,8(sp)
    80001acc:	6402                	ld	s0,0(sp)
    80001ace:	0141                	addi	sp,sp,16
    80001ad0:	8082                	ret
    first = 0;
    80001ad2:	00007797          	auipc	a5,0x7
    80001ad6:	d607a723          	sw	zero,-658(a5) # 80008840 <first.1>
    fsinit(ROOTDEV);
    80001ada:	4505                	li	a0,1
    80001adc:	00002097          	auipc	ra,0x2
    80001ae0:	982080e7          	jalr	-1662(ra) # 8000345e <fsinit>
    80001ae4:	bff9                	j	80001ac2 <forkret+0x22>

0000000080001ae6 <allocpid>:
{
    80001ae6:	1101                	addi	sp,sp,-32
    80001ae8:	ec06                	sd	ra,24(sp)
    80001aea:	e822                	sd	s0,16(sp)
    80001aec:	e426                	sd	s1,8(sp)
    80001aee:	e04a                	sd	s2,0(sp)
    80001af0:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001af2:	0000f917          	auipc	s2,0xf
    80001af6:	03e90913          	addi	s2,s2,62 # 80010b30 <pid_lock>
    80001afa:	854a                	mv	a0,s2
    80001afc:	fffff097          	auipc	ra,0xfffff
    80001b00:	142080e7          	jalr	322(ra) # 80000c3e <acquire>
  pid = nextpid;
    80001b04:	00007797          	auipc	a5,0x7
    80001b08:	d4078793          	addi	a5,a5,-704 # 80008844 <nextpid>
    80001b0c:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001b0e:	0014871b          	addiw	a4,s1,1
    80001b12:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001b14:	854a                	mv	a0,s2
    80001b16:	fffff097          	auipc	ra,0xfffff
    80001b1a:	1d8080e7          	jalr	472(ra) # 80000cee <release>
}
    80001b1e:	8526                	mv	a0,s1
    80001b20:	60e2                	ld	ra,24(sp)
    80001b22:	6442                	ld	s0,16(sp)
    80001b24:	64a2                	ld	s1,8(sp)
    80001b26:	6902                	ld	s2,0(sp)
    80001b28:	6105                	addi	sp,sp,32
    80001b2a:	8082                	ret

0000000080001b2c <proc_pagetable>:
{
    80001b2c:	1101                	addi	sp,sp,-32
    80001b2e:	ec06                	sd	ra,24(sp)
    80001b30:	e822                	sd	s0,16(sp)
    80001b32:	e426                	sd	s1,8(sp)
    80001b34:	e04a                	sd	s2,0(sp)
    80001b36:	1000                	addi	s0,sp,32
    80001b38:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001b3a:	00000097          	auipc	ra,0x0
    80001b3e:	87a080e7          	jalr	-1926(ra) # 800013b4 <uvmcreate>
    80001b42:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001b44:	c121                	beqz	a0,80001b84 <proc_pagetable+0x58>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001b46:	4729                	li	a4,10
    80001b48:	00005697          	auipc	a3,0x5
    80001b4c:	4b868693          	addi	a3,a3,1208 # 80007000 <_trampoline>
    80001b50:	6605                	lui	a2,0x1
    80001b52:	040005b7          	lui	a1,0x4000
    80001b56:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b58:	05b2                	slli	a1,a1,0xc
    80001b5a:	fffff097          	auipc	ra,0xfffff
    80001b5e:	5c0080e7          	jalr	1472(ra) # 8000111a <mappages>
    80001b62:	02054863          	bltz	a0,80001b92 <proc_pagetable+0x66>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001b66:	4719                	li	a4,6
    80001b68:	05893683          	ld	a3,88(s2)
    80001b6c:	6605                	lui	a2,0x1
    80001b6e:	020005b7          	lui	a1,0x2000
    80001b72:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b74:	05b6                	slli	a1,a1,0xd
    80001b76:	8526                	mv	a0,s1
    80001b78:	fffff097          	auipc	ra,0xfffff
    80001b7c:	5a2080e7          	jalr	1442(ra) # 8000111a <mappages>
    80001b80:	02054163          	bltz	a0,80001ba2 <proc_pagetable+0x76>
}
    80001b84:	8526                	mv	a0,s1
    80001b86:	60e2                	ld	ra,24(sp)
    80001b88:	6442                	ld	s0,16(sp)
    80001b8a:	64a2                	ld	s1,8(sp)
    80001b8c:	6902                	ld	s2,0(sp)
    80001b8e:	6105                	addi	sp,sp,32
    80001b90:	8082                	ret
    uvmfree(pagetable, 0);
    80001b92:	4581                	li	a1,0
    80001b94:	8526                	mv	a0,s1
    80001b96:	00000097          	auipc	ra,0x0
    80001b9a:	a38080e7          	jalr	-1480(ra) # 800015ce <uvmfree>
    return 0;
    80001b9e:	4481                	li	s1,0
    80001ba0:	b7d5                	j	80001b84 <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ba2:	4681                	li	a3,0
    80001ba4:	4605                	li	a2,1
    80001ba6:	040005b7          	lui	a1,0x4000
    80001baa:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bac:	05b2                	slli	a1,a1,0xc
    80001bae:	8526                	mv	a0,s1
    80001bb0:	fffff097          	auipc	ra,0xfffff
    80001bb4:	730080e7          	jalr	1840(ra) # 800012e0 <uvmunmap>
    uvmfree(pagetable, 0);
    80001bb8:	4581                	li	a1,0
    80001bba:	8526                	mv	a0,s1
    80001bbc:	00000097          	auipc	ra,0x0
    80001bc0:	a12080e7          	jalr	-1518(ra) # 800015ce <uvmfree>
    return 0;
    80001bc4:	4481                	li	s1,0
    80001bc6:	bf7d                	j	80001b84 <proc_pagetable+0x58>

0000000080001bc8 <proc_freepagetable>:
{
    80001bc8:	1101                	addi	sp,sp,-32
    80001bca:	ec06                	sd	ra,24(sp)
    80001bcc:	e822                	sd	s0,16(sp)
    80001bce:	e426                	sd	s1,8(sp)
    80001bd0:	e04a                	sd	s2,0(sp)
    80001bd2:	1000                	addi	s0,sp,32
    80001bd4:	84aa                	mv	s1,a0
    80001bd6:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001bd8:	4681                	li	a3,0
    80001bda:	4605                	li	a2,1
    80001bdc:	040005b7          	lui	a1,0x4000
    80001be0:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001be2:	05b2                	slli	a1,a1,0xc
    80001be4:	fffff097          	auipc	ra,0xfffff
    80001be8:	6fc080e7          	jalr	1788(ra) # 800012e0 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001bec:	4681                	li	a3,0
    80001bee:	4605                	li	a2,1
    80001bf0:	020005b7          	lui	a1,0x2000
    80001bf4:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001bf6:	05b6                	slli	a1,a1,0xd
    80001bf8:	8526                	mv	a0,s1
    80001bfa:	fffff097          	auipc	ra,0xfffff
    80001bfe:	6e6080e7          	jalr	1766(ra) # 800012e0 <uvmunmap>
  uvmfree(pagetable, sz);
    80001c02:	85ca                	mv	a1,s2
    80001c04:	8526                	mv	a0,s1
    80001c06:	00000097          	auipc	ra,0x0
    80001c0a:	9c8080e7          	jalr	-1592(ra) # 800015ce <uvmfree>
}
    80001c0e:	60e2                	ld	ra,24(sp)
    80001c10:	6442                	ld	s0,16(sp)
    80001c12:	64a2                	ld	s1,8(sp)
    80001c14:	6902                	ld	s2,0(sp)
    80001c16:	6105                	addi	sp,sp,32
    80001c18:	8082                	ret

0000000080001c1a <freeproc>:
{
    80001c1a:	1101                	addi	sp,sp,-32
    80001c1c:	ec06                	sd	ra,24(sp)
    80001c1e:	e822                	sd	s0,16(sp)
    80001c20:	e426                	sd	s1,8(sp)
    80001c22:	1000                	addi	s0,sp,32
    80001c24:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001c26:	6d28                	ld	a0,88(a0)
    80001c28:	c509                	beqz	a0,80001c32 <freeproc+0x18>
    kfree((void*)p->trapframe);
    80001c2a:	fffff097          	auipc	ra,0xfffff
    80001c2e:	e22080e7          	jalr	-478(ra) # 80000a4c <kfree>
  p->trapframe = 0;
    80001c32:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001c36:	68a8                	ld	a0,80(s1)
    80001c38:	c511                	beqz	a0,80001c44 <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    80001c3a:	64ac                	ld	a1,72(s1)
    80001c3c:	00000097          	auipc	ra,0x0
    80001c40:	f8c080e7          	jalr	-116(ra) # 80001bc8 <proc_freepagetable>
  p->pagetable = 0;
    80001c44:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001c48:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001c4c:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001c50:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001c54:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001c58:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001c5c:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001c60:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001c64:	0004ac23          	sw	zero,24(s1)
}
    80001c68:	60e2                	ld	ra,24(sp)
    80001c6a:	6442                	ld	s0,16(sp)
    80001c6c:	64a2                	ld	s1,8(sp)
    80001c6e:	6105                	addi	sp,sp,32
    80001c70:	8082                	ret

0000000080001c72 <allocproc>:
{
    80001c72:	1101                	addi	sp,sp,-32
    80001c74:	ec06                	sd	ra,24(sp)
    80001c76:	e822                	sd	s0,16(sp)
    80001c78:	e426                	sd	s1,8(sp)
    80001c7a:	e04a                	sd	s2,0(sp)
    80001c7c:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001c7e:	0000f497          	auipc	s1,0xf
    80001c82:	2e248493          	addi	s1,s1,738 # 80010f60 <proc>
    80001c86:	00015917          	auipc	s2,0x15
    80001c8a:	cda90913          	addi	s2,s2,-806 # 80016960 <tickslock>
    acquire(&p->lock);
    80001c8e:	8526                	mv	a0,s1
    80001c90:	fffff097          	auipc	ra,0xfffff
    80001c94:	fae080e7          	jalr	-82(ra) # 80000c3e <acquire>
    if(p->state == UNUSED) {
    80001c98:	4c9c                	lw	a5,24(s1)
    80001c9a:	cf81                	beqz	a5,80001cb2 <allocproc+0x40>
      release(&p->lock);
    80001c9c:	8526                	mv	a0,s1
    80001c9e:	fffff097          	auipc	ra,0xfffff
    80001ca2:	050080e7          	jalr	80(ra) # 80000cee <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001ca6:	16848493          	addi	s1,s1,360
    80001caa:	ff2492e3          	bne	s1,s2,80001c8e <allocproc+0x1c>
  return 0;
    80001cae:	4481                	li	s1,0
    80001cb0:	a889                	j	80001d02 <allocproc+0x90>
  p->pid = allocpid();
    80001cb2:	00000097          	auipc	ra,0x0
    80001cb6:	e34080e7          	jalr	-460(ra) # 80001ae6 <allocpid>
    80001cba:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001cbc:	4785                	li	a5,1
    80001cbe:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001cc0:	fffff097          	auipc	ra,0xfffff
    80001cc4:	e8a080e7          	jalr	-374(ra) # 80000b4a <kalloc>
    80001cc8:	892a                	mv	s2,a0
    80001cca:	eca8                	sd	a0,88(s1)
    80001ccc:	c131                	beqz	a0,80001d10 <allocproc+0x9e>
  p->pagetable = proc_pagetable(p);
    80001cce:	8526                	mv	a0,s1
    80001cd0:	00000097          	auipc	ra,0x0
    80001cd4:	e5c080e7          	jalr	-420(ra) # 80001b2c <proc_pagetable>
    80001cd8:	892a                	mv	s2,a0
    80001cda:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001cdc:	c531                	beqz	a0,80001d28 <allocproc+0xb6>
  memset(&p->context, 0, sizeof(p->context));
    80001cde:	07000613          	li	a2,112
    80001ce2:	4581                	li	a1,0
    80001ce4:	06048513          	addi	a0,s1,96
    80001ce8:	fffff097          	auipc	ra,0xfffff
    80001cec:	04e080e7          	jalr	78(ra) # 80000d36 <memset>
  p->context.ra = (uint64)forkret;
    80001cf0:	00000797          	auipc	a5,0x0
    80001cf4:	db078793          	addi	a5,a5,-592 # 80001aa0 <forkret>
    80001cf8:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001cfa:	60bc                	ld	a5,64(s1)
    80001cfc:	6705                	lui	a4,0x1
    80001cfe:	97ba                	add	a5,a5,a4
    80001d00:	f4bc                	sd	a5,104(s1)
}
    80001d02:	8526                	mv	a0,s1
    80001d04:	60e2                	ld	ra,24(sp)
    80001d06:	6442                	ld	s0,16(sp)
    80001d08:	64a2                	ld	s1,8(sp)
    80001d0a:	6902                	ld	s2,0(sp)
    80001d0c:	6105                	addi	sp,sp,32
    80001d0e:	8082                	ret
    freeproc(p);
    80001d10:	8526                	mv	a0,s1
    80001d12:	00000097          	auipc	ra,0x0
    80001d16:	f08080e7          	jalr	-248(ra) # 80001c1a <freeproc>
    release(&p->lock);
    80001d1a:	8526                	mv	a0,s1
    80001d1c:	fffff097          	auipc	ra,0xfffff
    80001d20:	fd2080e7          	jalr	-46(ra) # 80000cee <release>
    return 0;
    80001d24:	84ca                	mv	s1,s2
    80001d26:	bff1                	j	80001d02 <allocproc+0x90>
    freeproc(p);
    80001d28:	8526                	mv	a0,s1
    80001d2a:	00000097          	auipc	ra,0x0
    80001d2e:	ef0080e7          	jalr	-272(ra) # 80001c1a <freeproc>
    release(&p->lock);
    80001d32:	8526                	mv	a0,s1
    80001d34:	fffff097          	auipc	ra,0xfffff
    80001d38:	fba080e7          	jalr	-70(ra) # 80000cee <release>
    return 0;
    80001d3c:	84ca                	mv	s1,s2
    80001d3e:	b7d1                	j	80001d02 <allocproc+0x90>

0000000080001d40 <userinit>:
{
    80001d40:	1101                	addi	sp,sp,-32
    80001d42:	ec06                	sd	ra,24(sp)
    80001d44:	e822                	sd	s0,16(sp)
    80001d46:	e426                	sd	s1,8(sp)
    80001d48:	1000                	addi	s0,sp,32
  p = allocproc();
    80001d4a:	00000097          	auipc	ra,0x0
    80001d4e:	f28080e7          	jalr	-216(ra) # 80001c72 <allocproc>
    80001d52:	84aa                	mv	s1,a0
  initproc = p;
    80001d54:	00007797          	auipc	a5,0x7
    80001d58:	b6a7b223          	sd	a0,-1180(a5) # 800088b8 <initproc>
  uvmfirst(p->pagetable, initcode, sizeof(initcode));
    80001d5c:	03400613          	li	a2,52
    80001d60:	00007597          	auipc	a1,0x7
    80001d64:	af058593          	addi	a1,a1,-1296 # 80008850 <initcode>
    80001d68:	6928                	ld	a0,80(a0)
    80001d6a:	fffff097          	auipc	ra,0xfffff
    80001d6e:	678080e7          	jalr	1656(ra) # 800013e2 <uvmfirst>
  p->sz = PGSIZE;
    80001d72:	6785                	lui	a5,0x1
    80001d74:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      // user program counter
    80001d76:	6cb8                	ld	a4,88(s1)
    80001d78:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    80001d7c:	6cb8                	ld	a4,88(s1)
    80001d7e:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001d80:	4641                	li	a2,16
    80001d82:	00006597          	auipc	a1,0x6
    80001d86:	45e58593          	addi	a1,a1,1118 # 800081e0 <etext+0x1e0>
    80001d8a:	15848513          	addi	a0,s1,344
    80001d8e:	fffff097          	auipc	ra,0xfffff
    80001d92:	0fe080e7          	jalr	254(ra) # 80000e8c <safestrcpy>
  p->cwd = namei("/");
    80001d96:	00006517          	auipc	a0,0x6
    80001d9a:	45a50513          	addi	a0,a0,1114 # 800081f0 <etext+0x1f0>
    80001d9e:	00002097          	auipc	ra,0x2
    80001da2:	128080e7          	jalr	296(ra) # 80003ec6 <namei>
    80001da6:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001daa:	478d                	li	a5,3
    80001dac:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001dae:	8526                	mv	a0,s1
    80001db0:	fffff097          	auipc	ra,0xfffff
    80001db4:	f3e080e7          	jalr	-194(ra) # 80000cee <release>
}
    80001db8:	60e2                	ld	ra,24(sp)
    80001dba:	6442                	ld	s0,16(sp)
    80001dbc:	64a2                	ld	s1,8(sp)
    80001dbe:	6105                	addi	sp,sp,32
    80001dc0:	8082                	ret

0000000080001dc2 <growproc>:
{
    80001dc2:	1101                	addi	sp,sp,-32
    80001dc4:	ec06                	sd	ra,24(sp)
    80001dc6:	e822                	sd	s0,16(sp)
    80001dc8:	e426                	sd	s1,8(sp)
    80001dca:	e04a                	sd	s2,0(sp)
    80001dcc:	1000                	addi	s0,sp,32
    80001dce:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001dd0:	00000097          	auipc	ra,0x0
    80001dd4:	c98080e7          	jalr	-872(ra) # 80001a68 <myproc>
    80001dd8:	84aa                	mv	s1,a0
  sz = p->sz;
    80001dda:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001ddc:	01204c63          	bgtz	s2,80001df4 <growproc+0x32>
  } else if(n < 0){
    80001de0:	02094663          	bltz	s2,80001e0c <growproc+0x4a>
  p->sz = sz;
    80001de4:	e4ac                	sd	a1,72(s1)
  return 0;
    80001de6:	4501                	li	a0,0
}
    80001de8:	60e2                	ld	ra,24(sp)
    80001dea:	6442                	ld	s0,16(sp)
    80001dec:	64a2                	ld	s1,8(sp)
    80001dee:	6902                	ld	s2,0(sp)
    80001df0:	6105                	addi	sp,sp,32
    80001df2:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001df4:	4691                	li	a3,4
    80001df6:	00b90633          	add	a2,s2,a1
    80001dfa:	6928                	ld	a0,80(a0)
    80001dfc:	fffff097          	auipc	ra,0xfffff
    80001e00:	6a0080e7          	jalr	1696(ra) # 8000149c <uvmalloc>
    80001e04:	85aa                	mv	a1,a0
    80001e06:	fd79                	bnez	a0,80001de4 <growproc+0x22>
      return -1;
    80001e08:	557d                	li	a0,-1
    80001e0a:	bff9                	j	80001de8 <growproc+0x26>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001e0c:	00b90633          	add	a2,s2,a1
    80001e10:	6928                	ld	a0,80(a0)
    80001e12:	fffff097          	auipc	ra,0xfffff
    80001e16:	642080e7          	jalr	1602(ra) # 80001454 <uvmdealloc>
    80001e1a:	85aa                	mv	a1,a0
    80001e1c:	b7e1                	j	80001de4 <growproc+0x22>

0000000080001e1e <fork>:
{
    80001e1e:	7139                	addi	sp,sp,-64
    80001e20:	fc06                	sd	ra,56(sp)
    80001e22:	f822                	sd	s0,48(sp)
    80001e24:	f04a                	sd	s2,32(sp)
    80001e26:	e456                	sd	s5,8(sp)
    80001e28:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001e2a:	00000097          	auipc	ra,0x0
    80001e2e:	c3e080e7          	jalr	-962(ra) # 80001a68 <myproc>
    80001e32:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001e34:	00000097          	auipc	ra,0x0
    80001e38:	e3e080e7          	jalr	-450(ra) # 80001c72 <allocproc>
    80001e3c:	12050063          	beqz	a0,80001f5c <fork+0x13e>
    80001e40:	e852                	sd	s4,16(sp)
    80001e42:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001e44:	048ab603          	ld	a2,72(s5)
    80001e48:	692c                	ld	a1,80(a0)
    80001e4a:	050ab503          	ld	a0,80(s5)
    80001e4e:	fffff097          	auipc	ra,0xfffff
    80001e52:	7ba080e7          	jalr	1978(ra) # 80001608 <uvmcopy>
    80001e56:	04054a63          	bltz	a0,80001eaa <fork+0x8c>
    80001e5a:	f426                	sd	s1,40(sp)
    80001e5c:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001e5e:	048ab783          	ld	a5,72(s5)
    80001e62:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001e66:	058ab683          	ld	a3,88(s5)
    80001e6a:	87b6                	mv	a5,a3
    80001e6c:	058a3703          	ld	a4,88(s4)
    80001e70:	12068693          	addi	a3,a3,288
    80001e74:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001e78:	6788                	ld	a0,8(a5)
    80001e7a:	6b8c                	ld	a1,16(a5)
    80001e7c:	6f90                	ld	a2,24(a5)
    80001e7e:	01073023          	sd	a6,0(a4)
    80001e82:	e708                	sd	a0,8(a4)
    80001e84:	eb0c                	sd	a1,16(a4)
    80001e86:	ef10                	sd	a2,24(a4)
    80001e88:	02078793          	addi	a5,a5,32
    80001e8c:	02070713          	addi	a4,a4,32
    80001e90:	fed792e3          	bne	a5,a3,80001e74 <fork+0x56>
  np->trapframe->a0 = 0;
    80001e94:	058a3783          	ld	a5,88(s4)
    80001e98:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001e9c:	0d0a8493          	addi	s1,s5,208
    80001ea0:	0d0a0913          	addi	s2,s4,208
    80001ea4:	150a8993          	addi	s3,s5,336
    80001ea8:	a015                	j	80001ecc <fork+0xae>
    freeproc(np);
    80001eaa:	8552                	mv	a0,s4
    80001eac:	00000097          	auipc	ra,0x0
    80001eb0:	d6e080e7          	jalr	-658(ra) # 80001c1a <freeproc>
    release(&np->lock);
    80001eb4:	8552                	mv	a0,s4
    80001eb6:	fffff097          	auipc	ra,0xfffff
    80001eba:	e38080e7          	jalr	-456(ra) # 80000cee <release>
    return -1;
    80001ebe:	597d                	li	s2,-1
    80001ec0:	6a42                	ld	s4,16(sp)
    80001ec2:	a071                	j	80001f4e <fork+0x130>
  for(i = 0; i < NOFILE; i++)
    80001ec4:	04a1                	addi	s1,s1,8
    80001ec6:	0921                	addi	s2,s2,8
    80001ec8:	01348b63          	beq	s1,s3,80001ede <fork+0xc0>
    if(p->ofile[i])
    80001ecc:	6088                	ld	a0,0(s1)
    80001ece:	d97d                	beqz	a0,80001ec4 <fork+0xa6>
      np->ofile[i] = filedup(p->ofile[i]);
    80001ed0:	00002097          	auipc	ra,0x2
    80001ed4:	67a080e7          	jalr	1658(ra) # 8000454a <filedup>
    80001ed8:	00a93023          	sd	a0,0(s2)
    80001edc:	b7e5                	j	80001ec4 <fork+0xa6>
  np->cwd = idup(p->cwd);
    80001ede:	150ab503          	ld	a0,336(s5)
    80001ee2:	00001097          	auipc	ra,0x1
    80001ee6:	7c2080e7          	jalr	1986(ra) # 800036a4 <idup>
    80001eea:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001eee:	4641                	li	a2,16
    80001ef0:	158a8593          	addi	a1,s5,344
    80001ef4:	158a0513          	addi	a0,s4,344
    80001ef8:	fffff097          	auipc	ra,0xfffff
    80001efc:	f94080e7          	jalr	-108(ra) # 80000e8c <safestrcpy>
  pid = np->pid;
    80001f00:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001f04:	8552                	mv	a0,s4
    80001f06:	fffff097          	auipc	ra,0xfffff
    80001f0a:	de8080e7          	jalr	-536(ra) # 80000cee <release>
  acquire(&wait_lock);
    80001f0e:	0000f497          	auipc	s1,0xf
    80001f12:	c3a48493          	addi	s1,s1,-966 # 80010b48 <wait_lock>
    80001f16:	8526                	mv	a0,s1
    80001f18:	fffff097          	auipc	ra,0xfffff
    80001f1c:	d26080e7          	jalr	-730(ra) # 80000c3e <acquire>
  np->parent = p;
    80001f20:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001f24:	8526                	mv	a0,s1
    80001f26:	fffff097          	auipc	ra,0xfffff
    80001f2a:	dc8080e7          	jalr	-568(ra) # 80000cee <release>
  acquire(&np->lock);
    80001f2e:	8552                	mv	a0,s4
    80001f30:	fffff097          	auipc	ra,0xfffff
    80001f34:	d0e080e7          	jalr	-754(ra) # 80000c3e <acquire>
  np->state = RUNNABLE;
    80001f38:	478d                	li	a5,3
    80001f3a:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001f3e:	8552                	mv	a0,s4
    80001f40:	fffff097          	auipc	ra,0xfffff
    80001f44:	dae080e7          	jalr	-594(ra) # 80000cee <release>
  return pid;
    80001f48:	74a2                	ld	s1,40(sp)
    80001f4a:	69e2                	ld	s3,24(sp)
    80001f4c:	6a42                	ld	s4,16(sp)
}
    80001f4e:	854a                	mv	a0,s2
    80001f50:	70e2                	ld	ra,56(sp)
    80001f52:	7442                	ld	s0,48(sp)
    80001f54:	7902                	ld	s2,32(sp)
    80001f56:	6aa2                	ld	s5,8(sp)
    80001f58:	6121                	addi	sp,sp,64
    80001f5a:	8082                	ret
    return -1;
    80001f5c:	597d                	li	s2,-1
    80001f5e:	bfc5                	j	80001f4e <fork+0x130>

0000000080001f60 <scheduler>:
{
    80001f60:	7139                	addi	sp,sp,-64
    80001f62:	fc06                	sd	ra,56(sp)
    80001f64:	f822                	sd	s0,48(sp)
    80001f66:	f426                	sd	s1,40(sp)
    80001f68:	f04a                	sd	s2,32(sp)
    80001f6a:	ec4e                	sd	s3,24(sp)
    80001f6c:	e852                	sd	s4,16(sp)
    80001f6e:	e456                	sd	s5,8(sp)
    80001f70:	e05a                	sd	s6,0(sp)
    80001f72:	0080                	addi	s0,sp,64
    80001f74:	8792                	mv	a5,tp
  int id = r_tp();
    80001f76:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001f78:	00779a93          	slli	s5,a5,0x7
    80001f7c:	0000f717          	auipc	a4,0xf
    80001f80:	bb470713          	addi	a4,a4,-1100 # 80010b30 <pid_lock>
    80001f84:	9756                	add	a4,a4,s5
    80001f86:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001f8a:	0000f717          	auipc	a4,0xf
    80001f8e:	bde70713          	addi	a4,a4,-1058 # 80010b68 <cpus+0x8>
    80001f92:	9aba                	add	s5,s5,a4
      if(p->state == RUNNABLE) {
    80001f94:	498d                	li	s3,3
        p->state = RUNNING;
    80001f96:	4b11                	li	s6,4
        c->proc = p;
    80001f98:	079e                	slli	a5,a5,0x7
    80001f9a:	0000fa17          	auipc	s4,0xf
    80001f9e:	b96a0a13          	addi	s4,s4,-1130 # 80010b30 <pid_lock>
    80001fa2:	9a3e                	add	s4,s4,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001fa4:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001fa8:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001fac:	10079073          	csrw	sstatus,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    80001fb0:	0000f497          	auipc	s1,0xf
    80001fb4:	fb048493          	addi	s1,s1,-80 # 80010f60 <proc>
    80001fb8:	00015917          	auipc	s2,0x15
    80001fbc:	9a890913          	addi	s2,s2,-1624 # 80016960 <tickslock>
    80001fc0:	a811                	j	80001fd4 <scheduler+0x74>
      release(&p->lock);
    80001fc2:	8526                	mv	a0,s1
    80001fc4:	fffff097          	auipc	ra,0xfffff
    80001fc8:	d2a080e7          	jalr	-726(ra) # 80000cee <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001fcc:	16848493          	addi	s1,s1,360
    80001fd0:	fd248ae3          	beq	s1,s2,80001fa4 <scheduler+0x44>
      acquire(&p->lock);
    80001fd4:	8526                	mv	a0,s1
    80001fd6:	fffff097          	auipc	ra,0xfffff
    80001fda:	c68080e7          	jalr	-920(ra) # 80000c3e <acquire>
      if(p->state == RUNNABLE) {
    80001fde:	4c9c                	lw	a5,24(s1)
    80001fe0:	ff3791e3          	bne	a5,s3,80001fc2 <scheduler+0x62>
        p->state = RUNNING;
    80001fe4:	0164ac23          	sw	s6,24(s1)
        c->proc = p;
    80001fe8:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001fec:	06048593          	addi	a1,s1,96
    80001ff0:	8556                	mv	a0,s5
    80001ff2:	00000097          	auipc	ra,0x0
    80001ff6:	67e080e7          	jalr	1662(ra) # 80002670 <swtch>
        c->proc = 0;
    80001ffa:	020a3823          	sd	zero,48(s4)
    80001ffe:	b7d1                	j	80001fc2 <scheduler+0x62>

0000000080002000 <sched>:
{
    80002000:	7179                	addi	sp,sp,-48
    80002002:	f406                	sd	ra,40(sp)
    80002004:	f022                	sd	s0,32(sp)
    80002006:	ec26                	sd	s1,24(sp)
    80002008:	e84a                	sd	s2,16(sp)
    8000200a:	e44e                	sd	s3,8(sp)
    8000200c:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    8000200e:	00000097          	auipc	ra,0x0
    80002012:	a5a080e7          	jalr	-1446(ra) # 80001a68 <myproc>
    80002016:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80002018:	fffff097          	auipc	ra,0xfffff
    8000201c:	bac080e7          	jalr	-1108(ra) # 80000bc4 <holding>
    80002020:	c93d                	beqz	a0,80002096 <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002022:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80002024:	2781                	sext.w	a5,a5
    80002026:	079e                	slli	a5,a5,0x7
    80002028:	0000f717          	auipc	a4,0xf
    8000202c:	b0870713          	addi	a4,a4,-1272 # 80010b30 <pid_lock>
    80002030:	97ba                	add	a5,a5,a4
    80002032:	0a87a703          	lw	a4,168(a5)
    80002036:	4785                	li	a5,1
    80002038:	06f71763          	bne	a4,a5,800020a6 <sched+0xa6>
  if(p->state == RUNNING)
    8000203c:	4c98                	lw	a4,24(s1)
    8000203e:	4791                	li	a5,4
    80002040:	06f70b63          	beq	a4,a5,800020b6 <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002044:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002048:	8b89                	andi	a5,a5,2
  if(intr_get())
    8000204a:	efb5                	bnez	a5,800020c6 <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    8000204c:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    8000204e:	0000f917          	auipc	s2,0xf
    80002052:	ae290913          	addi	s2,s2,-1310 # 80010b30 <pid_lock>
    80002056:	2781                	sext.w	a5,a5
    80002058:	079e                	slli	a5,a5,0x7
    8000205a:	97ca                	add	a5,a5,s2
    8000205c:	0ac7a983          	lw	s3,172(a5)
    80002060:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002062:	2781                	sext.w	a5,a5
    80002064:	079e                	slli	a5,a5,0x7
    80002066:	0000f597          	auipc	a1,0xf
    8000206a:	b0258593          	addi	a1,a1,-1278 # 80010b68 <cpus+0x8>
    8000206e:	95be                	add	a1,a1,a5
    80002070:	06048513          	addi	a0,s1,96
    80002074:	00000097          	auipc	ra,0x0
    80002078:	5fc080e7          	jalr	1532(ra) # 80002670 <swtch>
    8000207c:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    8000207e:	2781                	sext.w	a5,a5
    80002080:	079e                	slli	a5,a5,0x7
    80002082:	993e                	add	s2,s2,a5
    80002084:	0b392623          	sw	s3,172(s2)
}
    80002088:	70a2                	ld	ra,40(sp)
    8000208a:	7402                	ld	s0,32(sp)
    8000208c:	64e2                	ld	s1,24(sp)
    8000208e:	6942                	ld	s2,16(sp)
    80002090:	69a2                	ld	s3,8(sp)
    80002092:	6145                	addi	sp,sp,48
    80002094:	8082                	ret
    panic("sched p->lock");
    80002096:	00006517          	auipc	a0,0x6
    8000209a:	16250513          	addi	a0,a0,354 # 800081f8 <etext+0x1f8>
    8000209e:	ffffe097          	auipc	ra,0xffffe
    800020a2:	4c2080e7          	jalr	1218(ra) # 80000560 <panic>
    panic("sched locks");
    800020a6:	00006517          	auipc	a0,0x6
    800020aa:	16250513          	addi	a0,a0,354 # 80008208 <etext+0x208>
    800020ae:	ffffe097          	auipc	ra,0xffffe
    800020b2:	4b2080e7          	jalr	1202(ra) # 80000560 <panic>
    panic("sched running");
    800020b6:	00006517          	auipc	a0,0x6
    800020ba:	16250513          	addi	a0,a0,354 # 80008218 <etext+0x218>
    800020be:	ffffe097          	auipc	ra,0xffffe
    800020c2:	4a2080e7          	jalr	1186(ra) # 80000560 <panic>
    panic("sched interruptible");
    800020c6:	00006517          	auipc	a0,0x6
    800020ca:	16250513          	addi	a0,a0,354 # 80008228 <etext+0x228>
    800020ce:	ffffe097          	auipc	ra,0xffffe
    800020d2:	492080e7          	jalr	1170(ra) # 80000560 <panic>

00000000800020d6 <yield>:
{
    800020d6:	1101                	addi	sp,sp,-32
    800020d8:	ec06                	sd	ra,24(sp)
    800020da:	e822                	sd	s0,16(sp)
    800020dc:	e426                	sd	s1,8(sp)
    800020de:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800020e0:	00000097          	auipc	ra,0x0
    800020e4:	988080e7          	jalr	-1656(ra) # 80001a68 <myproc>
    800020e8:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800020ea:	fffff097          	auipc	ra,0xfffff
    800020ee:	b54080e7          	jalr	-1196(ra) # 80000c3e <acquire>
  p->state = RUNNABLE;
    800020f2:	478d                	li	a5,3
    800020f4:	cc9c                	sw	a5,24(s1)
  sched();
    800020f6:	00000097          	auipc	ra,0x0
    800020fa:	f0a080e7          	jalr	-246(ra) # 80002000 <sched>
  release(&p->lock);
    800020fe:	8526                	mv	a0,s1
    80002100:	fffff097          	auipc	ra,0xfffff
    80002104:	bee080e7          	jalr	-1042(ra) # 80000cee <release>
}
    80002108:	60e2                	ld	ra,24(sp)
    8000210a:	6442                	ld	s0,16(sp)
    8000210c:	64a2                	ld	s1,8(sp)
    8000210e:	6105                	addi	sp,sp,32
    80002110:	8082                	ret

0000000080002112 <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80002112:	7179                	addi	sp,sp,-48
    80002114:	f406                	sd	ra,40(sp)
    80002116:	f022                	sd	s0,32(sp)
    80002118:	ec26                	sd	s1,24(sp)
    8000211a:	e84a                	sd	s2,16(sp)
    8000211c:	e44e                	sd	s3,8(sp)
    8000211e:	1800                	addi	s0,sp,48
    80002120:	89aa                	mv	s3,a0
    80002122:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002124:	00000097          	auipc	ra,0x0
    80002128:	944080e7          	jalr	-1724(ra) # 80001a68 <myproc>
    8000212c:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    8000212e:	fffff097          	auipc	ra,0xfffff
    80002132:	b10080e7          	jalr	-1264(ra) # 80000c3e <acquire>
  release(lk);
    80002136:	854a                	mv	a0,s2
    80002138:	fffff097          	auipc	ra,0xfffff
    8000213c:	bb6080e7          	jalr	-1098(ra) # 80000cee <release>

  // Go to sleep.
  p->chan = chan;
    80002140:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80002144:	4789                	li	a5,2
    80002146:	cc9c                	sw	a5,24(s1)

  sched();
    80002148:	00000097          	auipc	ra,0x0
    8000214c:	eb8080e7          	jalr	-328(ra) # 80002000 <sched>

  // Tidy up.
  p->chan = 0;
    80002150:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80002154:	8526                	mv	a0,s1
    80002156:	fffff097          	auipc	ra,0xfffff
    8000215a:	b98080e7          	jalr	-1128(ra) # 80000cee <release>
  acquire(lk);
    8000215e:	854a                	mv	a0,s2
    80002160:	fffff097          	auipc	ra,0xfffff
    80002164:	ade080e7          	jalr	-1314(ra) # 80000c3e <acquire>
}
    80002168:	70a2                	ld	ra,40(sp)
    8000216a:	7402                	ld	s0,32(sp)
    8000216c:	64e2                	ld	s1,24(sp)
    8000216e:	6942                	ld	s2,16(sp)
    80002170:	69a2                	ld	s3,8(sp)
    80002172:	6145                	addi	sp,sp,48
    80002174:	8082                	ret

0000000080002176 <wakeup>:

// Wake up all processes sleeping on chan.
// Must be called without any p->lock.
void
wakeup(void *chan)
{
    80002176:	7139                	addi	sp,sp,-64
    80002178:	fc06                	sd	ra,56(sp)
    8000217a:	f822                	sd	s0,48(sp)
    8000217c:	f426                	sd	s1,40(sp)
    8000217e:	f04a                	sd	s2,32(sp)
    80002180:	ec4e                	sd	s3,24(sp)
    80002182:	e852                	sd	s4,16(sp)
    80002184:	e456                	sd	s5,8(sp)
    80002186:	0080                	addi	s0,sp,64
    80002188:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    8000218a:	0000f497          	auipc	s1,0xf
    8000218e:	dd648493          	addi	s1,s1,-554 # 80010f60 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80002192:	4989                	li	s3,2
        p->state = RUNNABLE;
    80002194:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80002196:	00014917          	auipc	s2,0x14
    8000219a:	7ca90913          	addi	s2,s2,1994 # 80016960 <tickslock>
    8000219e:	a811                	j	800021b2 <wakeup+0x3c>
      }
      release(&p->lock);
    800021a0:	8526                	mv	a0,s1
    800021a2:	fffff097          	auipc	ra,0xfffff
    800021a6:	b4c080e7          	jalr	-1204(ra) # 80000cee <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800021aa:	16848493          	addi	s1,s1,360
    800021ae:	03248663          	beq	s1,s2,800021da <wakeup+0x64>
    if(p != myproc()){
    800021b2:	00000097          	auipc	ra,0x0
    800021b6:	8b6080e7          	jalr	-1866(ra) # 80001a68 <myproc>
    800021ba:	fea488e3          	beq	s1,a0,800021aa <wakeup+0x34>
      acquire(&p->lock);
    800021be:	8526                	mv	a0,s1
    800021c0:	fffff097          	auipc	ra,0xfffff
    800021c4:	a7e080e7          	jalr	-1410(ra) # 80000c3e <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    800021c8:	4c9c                	lw	a5,24(s1)
    800021ca:	fd379be3          	bne	a5,s3,800021a0 <wakeup+0x2a>
    800021ce:	709c                	ld	a5,32(s1)
    800021d0:	fd4798e3          	bne	a5,s4,800021a0 <wakeup+0x2a>
        p->state = RUNNABLE;
    800021d4:	0154ac23          	sw	s5,24(s1)
    800021d8:	b7e1                	j	800021a0 <wakeup+0x2a>
    }
  }
}
    800021da:	70e2                	ld	ra,56(sp)
    800021dc:	7442                	ld	s0,48(sp)
    800021de:	74a2                	ld	s1,40(sp)
    800021e0:	7902                	ld	s2,32(sp)
    800021e2:	69e2                	ld	s3,24(sp)
    800021e4:	6a42                	ld	s4,16(sp)
    800021e6:	6aa2                	ld	s5,8(sp)
    800021e8:	6121                	addi	sp,sp,64
    800021ea:	8082                	ret

00000000800021ec <reparent>:
{
    800021ec:	7179                	addi	sp,sp,-48
    800021ee:	f406                	sd	ra,40(sp)
    800021f0:	f022                	sd	s0,32(sp)
    800021f2:	ec26                	sd	s1,24(sp)
    800021f4:	e84a                	sd	s2,16(sp)
    800021f6:	e44e                	sd	s3,8(sp)
    800021f8:	e052                	sd	s4,0(sp)
    800021fa:	1800                	addi	s0,sp,48
    800021fc:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800021fe:	0000f497          	auipc	s1,0xf
    80002202:	d6248493          	addi	s1,s1,-670 # 80010f60 <proc>
      pp->parent = initproc;
    80002206:	00006a17          	auipc	s4,0x6
    8000220a:	6b2a0a13          	addi	s4,s4,1714 # 800088b8 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    8000220e:	00014997          	auipc	s3,0x14
    80002212:	75298993          	addi	s3,s3,1874 # 80016960 <tickslock>
    80002216:	a029                	j	80002220 <reparent+0x34>
    80002218:	16848493          	addi	s1,s1,360
    8000221c:	01348d63          	beq	s1,s3,80002236 <reparent+0x4a>
    if(pp->parent == p){
    80002220:	7c9c                	ld	a5,56(s1)
    80002222:	ff279be3          	bne	a5,s2,80002218 <reparent+0x2c>
      pp->parent = initproc;
    80002226:	000a3503          	ld	a0,0(s4)
    8000222a:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    8000222c:	00000097          	auipc	ra,0x0
    80002230:	f4a080e7          	jalr	-182(ra) # 80002176 <wakeup>
    80002234:	b7d5                	j	80002218 <reparent+0x2c>
}
    80002236:	70a2                	ld	ra,40(sp)
    80002238:	7402                	ld	s0,32(sp)
    8000223a:	64e2                	ld	s1,24(sp)
    8000223c:	6942                	ld	s2,16(sp)
    8000223e:	69a2                	ld	s3,8(sp)
    80002240:	6a02                	ld	s4,0(sp)
    80002242:	6145                	addi	sp,sp,48
    80002244:	8082                	ret

0000000080002246 <exit>:
{
    80002246:	7179                	addi	sp,sp,-48
    80002248:	f406                	sd	ra,40(sp)
    8000224a:	f022                	sd	s0,32(sp)
    8000224c:	ec26                	sd	s1,24(sp)
    8000224e:	e84a                	sd	s2,16(sp)
    80002250:	e44e                	sd	s3,8(sp)
    80002252:	e052                	sd	s4,0(sp)
    80002254:	1800                	addi	s0,sp,48
    80002256:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002258:	00000097          	auipc	ra,0x0
    8000225c:	810080e7          	jalr	-2032(ra) # 80001a68 <myproc>
    80002260:	89aa                	mv	s3,a0
  if(p == initproc)
    80002262:	00006797          	auipc	a5,0x6
    80002266:	6567b783          	ld	a5,1622(a5) # 800088b8 <initproc>
    8000226a:	0d050493          	addi	s1,a0,208
    8000226e:	15050913          	addi	s2,a0,336
    80002272:	00a79d63          	bne	a5,a0,8000228c <exit+0x46>
    panic("init exiting");
    80002276:	00006517          	auipc	a0,0x6
    8000227a:	fca50513          	addi	a0,a0,-54 # 80008240 <etext+0x240>
    8000227e:	ffffe097          	auipc	ra,0xffffe
    80002282:	2e2080e7          	jalr	738(ra) # 80000560 <panic>
  for(int fd = 0; fd < NOFILE; fd++){
    80002286:	04a1                	addi	s1,s1,8
    80002288:	01248b63          	beq	s1,s2,8000229e <exit+0x58>
    if(p->ofile[fd]){
    8000228c:	6088                	ld	a0,0(s1)
    8000228e:	dd65                	beqz	a0,80002286 <exit+0x40>
      fileclose(f);
    80002290:	00002097          	auipc	ra,0x2
    80002294:	30c080e7          	jalr	780(ra) # 8000459c <fileclose>
      p->ofile[fd] = 0;
    80002298:	0004b023          	sd	zero,0(s1)
    8000229c:	b7ed                	j	80002286 <exit+0x40>
  begin_op();
    8000229e:	00002097          	auipc	ra,0x2
    800022a2:	e2e080e7          	jalr	-466(ra) # 800040cc <begin_op>
  iput(p->cwd);
    800022a6:	1509b503          	ld	a0,336(s3)
    800022aa:	00001097          	auipc	ra,0x1
    800022ae:	5f6080e7          	jalr	1526(ra) # 800038a0 <iput>
  end_op();
    800022b2:	00002097          	auipc	ra,0x2
    800022b6:	e94080e7          	jalr	-364(ra) # 80004146 <end_op>
  p->cwd = 0;
    800022ba:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    800022be:	0000f497          	auipc	s1,0xf
    800022c2:	88a48493          	addi	s1,s1,-1910 # 80010b48 <wait_lock>
    800022c6:	8526                	mv	a0,s1
    800022c8:	fffff097          	auipc	ra,0xfffff
    800022cc:	976080e7          	jalr	-1674(ra) # 80000c3e <acquire>
  reparent(p);
    800022d0:	854e                	mv	a0,s3
    800022d2:	00000097          	auipc	ra,0x0
    800022d6:	f1a080e7          	jalr	-230(ra) # 800021ec <reparent>
  wakeup(p->parent);
    800022da:	0389b503          	ld	a0,56(s3)
    800022de:	00000097          	auipc	ra,0x0
    800022e2:	e98080e7          	jalr	-360(ra) # 80002176 <wakeup>
  acquire(&p->lock);
    800022e6:	854e                	mv	a0,s3
    800022e8:	fffff097          	auipc	ra,0xfffff
    800022ec:	956080e7          	jalr	-1706(ra) # 80000c3e <acquire>
  p->xstate = status;
    800022f0:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800022f4:	4795                	li	a5,5
    800022f6:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800022fa:	8526                	mv	a0,s1
    800022fc:	fffff097          	auipc	ra,0xfffff
    80002300:	9f2080e7          	jalr	-1550(ra) # 80000cee <release>
  sched();
    80002304:	00000097          	auipc	ra,0x0
    80002308:	cfc080e7          	jalr	-772(ra) # 80002000 <sched>
  panic("zombie exit");
    8000230c:	00006517          	auipc	a0,0x6
    80002310:	f4450513          	addi	a0,a0,-188 # 80008250 <etext+0x250>
    80002314:	ffffe097          	auipc	ra,0xffffe
    80002318:	24c080e7          	jalr	588(ra) # 80000560 <panic>

000000008000231c <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    8000231c:	7179                	addi	sp,sp,-48
    8000231e:	f406                	sd	ra,40(sp)
    80002320:	f022                	sd	s0,32(sp)
    80002322:	ec26                	sd	s1,24(sp)
    80002324:	e84a                	sd	s2,16(sp)
    80002326:	e44e                	sd	s3,8(sp)
    80002328:	1800                	addi	s0,sp,48
    8000232a:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    8000232c:	0000f497          	auipc	s1,0xf
    80002330:	c3448493          	addi	s1,s1,-972 # 80010f60 <proc>
    80002334:	00014997          	auipc	s3,0x14
    80002338:	62c98993          	addi	s3,s3,1580 # 80016960 <tickslock>
    acquire(&p->lock);
    8000233c:	8526                	mv	a0,s1
    8000233e:	fffff097          	auipc	ra,0xfffff
    80002342:	900080e7          	jalr	-1792(ra) # 80000c3e <acquire>
    if(p->pid == pid){
    80002346:	589c                	lw	a5,48(s1)
    80002348:	01278d63          	beq	a5,s2,80002362 <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    8000234c:	8526                	mv	a0,s1
    8000234e:	fffff097          	auipc	ra,0xfffff
    80002352:	9a0080e7          	jalr	-1632(ra) # 80000cee <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002356:	16848493          	addi	s1,s1,360
    8000235a:	ff3491e3          	bne	s1,s3,8000233c <kill+0x20>
  }
  return -1;
    8000235e:	557d                	li	a0,-1
    80002360:	a829                	j	8000237a <kill+0x5e>
      p->killed = 1;
    80002362:	4785                	li	a5,1
    80002364:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80002366:	4c98                	lw	a4,24(s1)
    80002368:	4789                	li	a5,2
    8000236a:	00f70f63          	beq	a4,a5,80002388 <kill+0x6c>
      release(&p->lock);
    8000236e:	8526                	mv	a0,s1
    80002370:	fffff097          	auipc	ra,0xfffff
    80002374:	97e080e7          	jalr	-1666(ra) # 80000cee <release>
      return 0;
    80002378:	4501                	li	a0,0
}
    8000237a:	70a2                	ld	ra,40(sp)
    8000237c:	7402                	ld	s0,32(sp)
    8000237e:	64e2                	ld	s1,24(sp)
    80002380:	6942                	ld	s2,16(sp)
    80002382:	69a2                	ld	s3,8(sp)
    80002384:	6145                	addi	sp,sp,48
    80002386:	8082                	ret
        p->state = RUNNABLE;
    80002388:	478d                	li	a5,3
    8000238a:	cc9c                	sw	a5,24(s1)
    8000238c:	b7cd                	j	8000236e <kill+0x52>

000000008000238e <setkilled>:

void
setkilled(struct proc *p)
{
    8000238e:	1101                	addi	sp,sp,-32
    80002390:	ec06                	sd	ra,24(sp)
    80002392:	e822                	sd	s0,16(sp)
    80002394:	e426                	sd	s1,8(sp)
    80002396:	1000                	addi	s0,sp,32
    80002398:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000239a:	fffff097          	auipc	ra,0xfffff
    8000239e:	8a4080e7          	jalr	-1884(ra) # 80000c3e <acquire>
  p->killed = 1;
    800023a2:	4785                	li	a5,1
    800023a4:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800023a6:	8526                	mv	a0,s1
    800023a8:	fffff097          	auipc	ra,0xfffff
    800023ac:	946080e7          	jalr	-1722(ra) # 80000cee <release>
}
    800023b0:	60e2                	ld	ra,24(sp)
    800023b2:	6442                	ld	s0,16(sp)
    800023b4:	64a2                	ld	s1,8(sp)
    800023b6:	6105                	addi	sp,sp,32
    800023b8:	8082                	ret

00000000800023ba <killed>:

int
killed(struct proc *p)
{
    800023ba:	1101                	addi	sp,sp,-32
    800023bc:	ec06                	sd	ra,24(sp)
    800023be:	e822                	sd	s0,16(sp)
    800023c0:	e426                	sd	s1,8(sp)
    800023c2:	e04a                	sd	s2,0(sp)
    800023c4:	1000                	addi	s0,sp,32
    800023c6:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800023c8:	fffff097          	auipc	ra,0xfffff
    800023cc:	876080e7          	jalr	-1930(ra) # 80000c3e <acquire>
  k = p->killed;
    800023d0:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    800023d4:	8526                	mv	a0,s1
    800023d6:	fffff097          	auipc	ra,0xfffff
    800023da:	918080e7          	jalr	-1768(ra) # 80000cee <release>
  return k;
}
    800023de:	854a                	mv	a0,s2
    800023e0:	60e2                	ld	ra,24(sp)
    800023e2:	6442                	ld	s0,16(sp)
    800023e4:	64a2                	ld	s1,8(sp)
    800023e6:	6902                	ld	s2,0(sp)
    800023e8:	6105                	addi	sp,sp,32
    800023ea:	8082                	ret

00000000800023ec <wait>:
{
    800023ec:	715d                	addi	sp,sp,-80
    800023ee:	e486                	sd	ra,72(sp)
    800023f0:	e0a2                	sd	s0,64(sp)
    800023f2:	fc26                	sd	s1,56(sp)
    800023f4:	f84a                	sd	s2,48(sp)
    800023f6:	f44e                	sd	s3,40(sp)
    800023f8:	f052                	sd	s4,32(sp)
    800023fa:	ec56                	sd	s5,24(sp)
    800023fc:	e85a                	sd	s6,16(sp)
    800023fe:	e45e                	sd	s7,8(sp)
    80002400:	0880                	addi	s0,sp,80
    80002402:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80002404:	fffff097          	auipc	ra,0xfffff
    80002408:	664080e7          	jalr	1636(ra) # 80001a68 <myproc>
    8000240c:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000240e:	0000e517          	auipc	a0,0xe
    80002412:	73a50513          	addi	a0,a0,1850 # 80010b48 <wait_lock>
    80002416:	fffff097          	auipc	ra,0xfffff
    8000241a:	828080e7          	jalr	-2008(ra) # 80000c3e <acquire>
        if(pp->state == ZOMBIE){
    8000241e:	4a15                	li	s4,5
        havekids = 1;
    80002420:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002422:	00014997          	auipc	s3,0x14
    80002426:	53e98993          	addi	s3,s3,1342 # 80016960 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    8000242a:	0000eb97          	auipc	s7,0xe
    8000242e:	71eb8b93          	addi	s7,s7,1822 # 80010b48 <wait_lock>
    80002432:	a0c9                	j	800024f4 <wait+0x108>
          pid = pp->pid;
    80002434:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002438:	000b0e63          	beqz	s6,80002454 <wait+0x68>
    8000243c:	4691                	li	a3,4
    8000243e:	02c48613          	addi	a2,s1,44
    80002442:	85da                	mv	a1,s6
    80002444:	05093503          	ld	a0,80(s2)
    80002448:	fffff097          	auipc	ra,0xfffff
    8000244c:	2c8080e7          	jalr	712(ra) # 80001710 <copyout>
    80002450:	04054063          	bltz	a0,80002490 <wait+0xa4>
          freeproc(pp);
    80002454:	8526                	mv	a0,s1
    80002456:	fffff097          	auipc	ra,0xfffff
    8000245a:	7c4080e7          	jalr	1988(ra) # 80001c1a <freeproc>
          release(&pp->lock);
    8000245e:	8526                	mv	a0,s1
    80002460:	fffff097          	auipc	ra,0xfffff
    80002464:	88e080e7          	jalr	-1906(ra) # 80000cee <release>
          release(&wait_lock);
    80002468:	0000e517          	auipc	a0,0xe
    8000246c:	6e050513          	addi	a0,a0,1760 # 80010b48 <wait_lock>
    80002470:	fffff097          	auipc	ra,0xfffff
    80002474:	87e080e7          	jalr	-1922(ra) # 80000cee <release>
}
    80002478:	854e                	mv	a0,s3
    8000247a:	60a6                	ld	ra,72(sp)
    8000247c:	6406                	ld	s0,64(sp)
    8000247e:	74e2                	ld	s1,56(sp)
    80002480:	7942                	ld	s2,48(sp)
    80002482:	79a2                	ld	s3,40(sp)
    80002484:	7a02                	ld	s4,32(sp)
    80002486:	6ae2                	ld	s5,24(sp)
    80002488:	6b42                	ld	s6,16(sp)
    8000248a:	6ba2                	ld	s7,8(sp)
    8000248c:	6161                	addi	sp,sp,80
    8000248e:	8082                	ret
            release(&pp->lock);
    80002490:	8526                	mv	a0,s1
    80002492:	fffff097          	auipc	ra,0xfffff
    80002496:	85c080e7          	jalr	-1956(ra) # 80000cee <release>
            release(&wait_lock);
    8000249a:	0000e517          	auipc	a0,0xe
    8000249e:	6ae50513          	addi	a0,a0,1710 # 80010b48 <wait_lock>
    800024a2:	fffff097          	auipc	ra,0xfffff
    800024a6:	84c080e7          	jalr	-1972(ra) # 80000cee <release>
            return -1;
    800024aa:	59fd                	li	s3,-1
    800024ac:	b7f1                	j	80002478 <wait+0x8c>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800024ae:	16848493          	addi	s1,s1,360
    800024b2:	03348463          	beq	s1,s3,800024da <wait+0xee>
      if(pp->parent == p){
    800024b6:	7c9c                	ld	a5,56(s1)
    800024b8:	ff279be3          	bne	a5,s2,800024ae <wait+0xc2>
        acquire(&pp->lock);
    800024bc:	8526                	mv	a0,s1
    800024be:	ffffe097          	auipc	ra,0xffffe
    800024c2:	780080e7          	jalr	1920(ra) # 80000c3e <acquire>
        if(pp->state == ZOMBIE){
    800024c6:	4c9c                	lw	a5,24(s1)
    800024c8:	f74786e3          	beq	a5,s4,80002434 <wait+0x48>
        release(&pp->lock);
    800024cc:	8526                	mv	a0,s1
    800024ce:	fffff097          	auipc	ra,0xfffff
    800024d2:	820080e7          	jalr	-2016(ra) # 80000cee <release>
        havekids = 1;
    800024d6:	8756                	mv	a4,s5
    800024d8:	bfd9                	j	800024ae <wait+0xc2>
    if(!havekids || killed(p)){
    800024da:	c31d                	beqz	a4,80002500 <wait+0x114>
    800024dc:	854a                	mv	a0,s2
    800024de:	00000097          	auipc	ra,0x0
    800024e2:	edc080e7          	jalr	-292(ra) # 800023ba <killed>
    800024e6:	ed09                	bnez	a0,80002500 <wait+0x114>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800024e8:	85de                	mv	a1,s7
    800024ea:	854a                	mv	a0,s2
    800024ec:	00000097          	auipc	ra,0x0
    800024f0:	c26080e7          	jalr	-986(ra) # 80002112 <sleep>
    havekids = 0;
    800024f4:	4701                	li	a4,0
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800024f6:	0000f497          	auipc	s1,0xf
    800024fa:	a6a48493          	addi	s1,s1,-1430 # 80010f60 <proc>
    800024fe:	bf65                	j	800024b6 <wait+0xca>
      release(&wait_lock);
    80002500:	0000e517          	auipc	a0,0xe
    80002504:	64850513          	addi	a0,a0,1608 # 80010b48 <wait_lock>
    80002508:	ffffe097          	auipc	ra,0xffffe
    8000250c:	7e6080e7          	jalr	2022(ra) # 80000cee <release>
      return -1;
    80002510:	59fd                	li	s3,-1
    80002512:	b79d                	j	80002478 <wait+0x8c>

0000000080002514 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002514:	7179                	addi	sp,sp,-48
    80002516:	f406                	sd	ra,40(sp)
    80002518:	f022                	sd	s0,32(sp)
    8000251a:	ec26                	sd	s1,24(sp)
    8000251c:	e84a                	sd	s2,16(sp)
    8000251e:	e44e                	sd	s3,8(sp)
    80002520:	e052                	sd	s4,0(sp)
    80002522:	1800                	addi	s0,sp,48
    80002524:	84aa                	mv	s1,a0
    80002526:	892e                	mv	s2,a1
    80002528:	89b2                	mv	s3,a2
    8000252a:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000252c:	fffff097          	auipc	ra,0xfffff
    80002530:	53c080e7          	jalr	1340(ra) # 80001a68 <myproc>
  if(user_dst){
    80002534:	c08d                	beqz	s1,80002556 <either_copyout+0x42>
    return copyout(p->pagetable, dst, src, len);
    80002536:	86d2                	mv	a3,s4
    80002538:	864e                	mv	a2,s3
    8000253a:	85ca                	mv	a1,s2
    8000253c:	6928                	ld	a0,80(a0)
    8000253e:	fffff097          	auipc	ra,0xfffff
    80002542:	1d2080e7          	jalr	466(ra) # 80001710 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002546:	70a2                	ld	ra,40(sp)
    80002548:	7402                	ld	s0,32(sp)
    8000254a:	64e2                	ld	s1,24(sp)
    8000254c:	6942                	ld	s2,16(sp)
    8000254e:	69a2                	ld	s3,8(sp)
    80002550:	6a02                	ld	s4,0(sp)
    80002552:	6145                	addi	sp,sp,48
    80002554:	8082                	ret
    memmove((char *)dst, src, len);
    80002556:	000a061b          	sext.w	a2,s4
    8000255a:	85ce                	mv	a1,s3
    8000255c:	854a                	mv	a0,s2
    8000255e:	fffff097          	auipc	ra,0xfffff
    80002562:	83c080e7          	jalr	-1988(ra) # 80000d9a <memmove>
    return 0;
    80002566:	8526                	mv	a0,s1
    80002568:	bff9                	j	80002546 <either_copyout+0x32>

000000008000256a <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    8000256a:	7179                	addi	sp,sp,-48
    8000256c:	f406                	sd	ra,40(sp)
    8000256e:	f022                	sd	s0,32(sp)
    80002570:	ec26                	sd	s1,24(sp)
    80002572:	e84a                	sd	s2,16(sp)
    80002574:	e44e                	sd	s3,8(sp)
    80002576:	e052                	sd	s4,0(sp)
    80002578:	1800                	addi	s0,sp,48
    8000257a:	892a                	mv	s2,a0
    8000257c:	84ae                	mv	s1,a1
    8000257e:	89b2                	mv	s3,a2
    80002580:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002582:	fffff097          	auipc	ra,0xfffff
    80002586:	4e6080e7          	jalr	1254(ra) # 80001a68 <myproc>
  if(user_src){
    8000258a:	c08d                	beqz	s1,800025ac <either_copyin+0x42>
    return copyin(p->pagetable, dst, src, len);
    8000258c:	86d2                	mv	a3,s4
    8000258e:	864e                	mv	a2,s3
    80002590:	85ca                	mv	a1,s2
    80002592:	6928                	ld	a0,80(a0)
    80002594:	fffff097          	auipc	ra,0xfffff
    80002598:	208080e7          	jalr	520(ra) # 8000179c <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    8000259c:	70a2                	ld	ra,40(sp)
    8000259e:	7402                	ld	s0,32(sp)
    800025a0:	64e2                	ld	s1,24(sp)
    800025a2:	6942                	ld	s2,16(sp)
    800025a4:	69a2                	ld	s3,8(sp)
    800025a6:	6a02                	ld	s4,0(sp)
    800025a8:	6145                	addi	sp,sp,48
    800025aa:	8082                	ret
    memmove(dst, (char*)src, len);
    800025ac:	000a061b          	sext.w	a2,s4
    800025b0:	85ce                	mv	a1,s3
    800025b2:	854a                	mv	a0,s2
    800025b4:	ffffe097          	auipc	ra,0xffffe
    800025b8:	7e6080e7          	jalr	2022(ra) # 80000d9a <memmove>
    return 0;
    800025bc:	8526                	mv	a0,s1
    800025be:	bff9                	j	8000259c <either_copyin+0x32>

00000000800025c0 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800025c0:	715d                	addi	sp,sp,-80
    800025c2:	e486                	sd	ra,72(sp)
    800025c4:	e0a2                	sd	s0,64(sp)
    800025c6:	fc26                	sd	s1,56(sp)
    800025c8:	f84a                	sd	s2,48(sp)
    800025ca:	f44e                	sd	s3,40(sp)
    800025cc:	f052                	sd	s4,32(sp)
    800025ce:	ec56                	sd	s5,24(sp)
    800025d0:	e85a                	sd	s6,16(sp)
    800025d2:	e45e                	sd	s7,8(sp)
    800025d4:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    800025d6:	00006517          	auipc	a0,0x6
    800025da:	a3a50513          	addi	a0,a0,-1478 # 80008010 <etext+0x10>
    800025de:	ffffe097          	auipc	ra,0xffffe
    800025e2:	fcc080e7          	jalr	-52(ra) # 800005aa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800025e6:	0000f497          	auipc	s1,0xf
    800025ea:	ad248493          	addi	s1,s1,-1326 # 800110b8 <proc+0x158>
    800025ee:	00014917          	auipc	s2,0x14
    800025f2:	4ca90913          	addi	s2,s2,1226 # 80016ab8 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025f6:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    800025f8:	00006997          	auipc	s3,0x6
    800025fc:	c6898993          	addi	s3,s3,-920 # 80008260 <etext+0x260>
    printf("%d %s %s", p->pid, state, p->name);
    80002600:	00006a97          	auipc	s5,0x6
    80002604:	c68a8a93          	addi	s5,s5,-920 # 80008268 <etext+0x268>
    printf("\n");
    80002608:	00006a17          	auipc	s4,0x6
    8000260c:	a08a0a13          	addi	s4,s4,-1528 # 80008010 <etext+0x10>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002610:	00006b97          	auipc	s7,0x6
    80002614:	130b8b93          	addi	s7,s7,304 # 80008740 <states.0>
    80002618:	a00d                	j	8000263a <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    8000261a:	ed86a583          	lw	a1,-296(a3)
    8000261e:	8556                	mv	a0,s5
    80002620:	ffffe097          	auipc	ra,0xffffe
    80002624:	f8a080e7          	jalr	-118(ra) # 800005aa <printf>
    printf("\n");
    80002628:	8552                	mv	a0,s4
    8000262a:	ffffe097          	auipc	ra,0xffffe
    8000262e:	f80080e7          	jalr	-128(ra) # 800005aa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002632:	16848493          	addi	s1,s1,360
    80002636:	03248263          	beq	s1,s2,8000265a <procdump+0x9a>
    if(p->state == UNUSED)
    8000263a:	86a6                	mv	a3,s1
    8000263c:	ec04a783          	lw	a5,-320(s1)
    80002640:	dbed                	beqz	a5,80002632 <procdump+0x72>
      state = "???";
    80002642:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002644:	fcfb6be3          	bltu	s6,a5,8000261a <procdump+0x5a>
    80002648:	02079713          	slli	a4,a5,0x20
    8000264c:	01d75793          	srli	a5,a4,0x1d
    80002650:	97de                	add	a5,a5,s7
    80002652:	6390                	ld	a2,0(a5)
    80002654:	f279                	bnez	a2,8000261a <procdump+0x5a>
      state = "???";
    80002656:	864e                	mv	a2,s3
    80002658:	b7c9                	j	8000261a <procdump+0x5a>
  }
}
    8000265a:	60a6                	ld	ra,72(sp)
    8000265c:	6406                	ld	s0,64(sp)
    8000265e:	74e2                	ld	s1,56(sp)
    80002660:	7942                	ld	s2,48(sp)
    80002662:	79a2                	ld	s3,40(sp)
    80002664:	7a02                	ld	s4,32(sp)
    80002666:	6ae2                	ld	s5,24(sp)
    80002668:	6b42                	ld	s6,16(sp)
    8000266a:	6ba2                	ld	s7,8(sp)
    8000266c:	6161                	addi	sp,sp,80
    8000266e:	8082                	ret

0000000080002670 <swtch>:
    80002670:	00153023          	sd	ra,0(a0)
    80002674:	00253423          	sd	sp,8(a0)
    80002678:	e900                	sd	s0,16(a0)
    8000267a:	ed04                	sd	s1,24(a0)
    8000267c:	03253023          	sd	s2,32(a0)
    80002680:	03353423          	sd	s3,40(a0)
    80002684:	03453823          	sd	s4,48(a0)
    80002688:	03553c23          	sd	s5,56(a0)
    8000268c:	05653023          	sd	s6,64(a0)
    80002690:	05753423          	sd	s7,72(a0)
    80002694:	05853823          	sd	s8,80(a0)
    80002698:	05953c23          	sd	s9,88(a0)
    8000269c:	07a53023          	sd	s10,96(a0)
    800026a0:	07b53423          	sd	s11,104(a0)
    800026a4:	0005b083          	ld	ra,0(a1)
    800026a8:	0085b103          	ld	sp,8(a1)
    800026ac:	6980                	ld	s0,16(a1)
    800026ae:	6d84                	ld	s1,24(a1)
    800026b0:	0205b903          	ld	s2,32(a1)
    800026b4:	0285b983          	ld	s3,40(a1)
    800026b8:	0305ba03          	ld	s4,48(a1)
    800026bc:	0385ba83          	ld	s5,56(a1)
    800026c0:	0405bb03          	ld	s6,64(a1)
    800026c4:	0485bb83          	ld	s7,72(a1)
    800026c8:	0505bc03          	ld	s8,80(a1)
    800026cc:	0585bc83          	ld	s9,88(a1)
    800026d0:	0605bd03          	ld	s10,96(a1)
    800026d4:	0685bd83          	ld	s11,104(a1)
    800026d8:	8082                	ret

00000000800026da <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800026da:	1141                	addi	sp,sp,-16
    800026dc:	e406                	sd	ra,8(sp)
    800026de:	e022                	sd	s0,0(sp)
    800026e0:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800026e2:	00006597          	auipc	a1,0x6
    800026e6:	bc658593          	addi	a1,a1,-1082 # 800082a8 <etext+0x2a8>
    800026ea:	00014517          	auipc	a0,0x14
    800026ee:	27650513          	addi	a0,a0,630 # 80016960 <tickslock>
    800026f2:	ffffe097          	auipc	ra,0xffffe
    800026f6:	4b8080e7          	jalr	1208(ra) # 80000baa <initlock>
}
    800026fa:	60a2                	ld	ra,8(sp)
    800026fc:	6402                	ld	s0,0(sp)
    800026fe:	0141                	addi	sp,sp,16
    80002700:	8082                	ret

0000000080002702 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002702:	1141                	addi	sp,sp,-16
    80002704:	e406                	sd	ra,8(sp)
    80002706:	e022                	sd	s0,0(sp)
    80002708:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000270a:	00003797          	auipc	a5,0x3
    8000270e:	5d678793          	addi	a5,a5,1494 # 80005ce0 <kernelvec>
    80002712:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002716:	60a2                	ld	ra,8(sp)
    80002718:	6402                	ld	s0,0(sp)
    8000271a:	0141                	addi	sp,sp,16
    8000271c:	8082                	ret

000000008000271e <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    8000271e:	1141                	addi	sp,sp,-16
    80002720:	e406                	sd	ra,8(sp)
    80002722:	e022                	sd	s0,0(sp)
    80002724:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002726:	fffff097          	auipc	ra,0xfffff
    8000272a:	342080e7          	jalr	834(ra) # 80001a68 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000272e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002732:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002734:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002738:	00005697          	auipc	a3,0x5
    8000273c:	8c868693          	addi	a3,a3,-1848 # 80007000 <_trampoline>
    80002740:	00005717          	auipc	a4,0x5
    80002744:	8c070713          	addi	a4,a4,-1856 # 80007000 <_trampoline>
    80002748:	8f15                	sub	a4,a4,a3
    8000274a:	040007b7          	lui	a5,0x4000
    8000274e:	17fd                	addi	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    80002750:	07b2                	slli	a5,a5,0xc
    80002752:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002754:	10571073          	csrw	stvec,a4
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002758:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    8000275a:	18002673          	csrr	a2,satp
    8000275e:	e310                	sd	a2,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002760:	6d30                	ld	a2,88(a0)
    80002762:	6138                	ld	a4,64(a0)
    80002764:	6585                	lui	a1,0x1
    80002766:	972e                	add	a4,a4,a1
    80002768:	e618                	sd	a4,8(a2)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000276a:	6d38                	ld	a4,88(a0)
    8000276c:	00000617          	auipc	a2,0x0
    80002770:	13860613          	addi	a2,a2,312 # 800028a4 <usertrap>
    80002774:	eb10                	sd	a2,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80002776:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002778:	8612                	mv	a2,tp
    8000277a:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000277c:	10002773          	csrr	a4,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002780:	eff77713          	andi	a4,a4,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002784:	02076713          	ori	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002788:	10071073          	csrw	sstatus,a4
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    8000278c:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000278e:	6f18                	ld	a4,24(a4)
    80002790:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    80002794:	6928                	ld	a0,80(a0)
    80002796:	8131                	srli	a0,a0,0xc

  // jump to userret in trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80002798:	00005717          	auipc	a4,0x5
    8000279c:	90470713          	addi	a4,a4,-1788 # 8000709c <userret>
    800027a0:	8f15                	sub	a4,a4,a3
    800027a2:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800027a4:	577d                	li	a4,-1
    800027a6:	177e                	slli	a4,a4,0x3f
    800027a8:	8d59                	or	a0,a0,a4
    800027aa:	9782                	jalr	a5
}
    800027ac:	60a2                	ld	ra,8(sp)
    800027ae:	6402                	ld	s0,0(sp)
    800027b0:	0141                	addi	sp,sp,16
    800027b2:	8082                	ret

00000000800027b4 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800027b4:	1101                	addi	sp,sp,-32
    800027b6:	ec06                	sd	ra,24(sp)
    800027b8:	e822                	sd	s0,16(sp)
    800027ba:	e426                	sd	s1,8(sp)
    800027bc:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    800027be:	00014497          	auipc	s1,0x14
    800027c2:	1a248493          	addi	s1,s1,418 # 80016960 <tickslock>
    800027c6:	8526                	mv	a0,s1
    800027c8:	ffffe097          	auipc	ra,0xffffe
    800027cc:	476080e7          	jalr	1142(ra) # 80000c3e <acquire>
  ticks++;
    800027d0:	00006517          	auipc	a0,0x6
    800027d4:	0f050513          	addi	a0,a0,240 # 800088c0 <ticks>
    800027d8:	411c                	lw	a5,0(a0)
    800027da:	2785                	addiw	a5,a5,1
    800027dc:	c11c                	sw	a5,0(a0)
  wakeup(&ticks);
    800027de:	00000097          	auipc	ra,0x0
    800027e2:	998080e7          	jalr	-1640(ra) # 80002176 <wakeup>
  release(&tickslock);
    800027e6:	8526                	mv	a0,s1
    800027e8:	ffffe097          	auipc	ra,0xffffe
    800027ec:	506080e7          	jalr	1286(ra) # 80000cee <release>
}
    800027f0:	60e2                	ld	ra,24(sp)
    800027f2:	6442                	ld	s0,16(sp)
    800027f4:	64a2                	ld	s1,8(sp)
    800027f6:	6105                	addi	sp,sp,32
    800027f8:	8082                	ret

00000000800027fa <devintr>:
  asm volatile("csrr %0, scause" : "=r" (x) );
    800027fa:	142027f3          	csrr	a5,scause
    // the SSIP bit in sip.
    w_sip(r_sip() & ~2);

    return 2;
  } else {
    return 0;
    800027fe:	4501                	li	a0,0
  if((scause & 0x8000000000000000L) &&
    80002800:	0a07d163          	bgez	a5,800028a2 <devintr+0xa8>
{
    80002804:	1101                	addi	sp,sp,-32
    80002806:	ec06                	sd	ra,24(sp)
    80002808:	e822                	sd	s0,16(sp)
    8000280a:	1000                	addi	s0,sp,32
     (scause & 0xff) == 9){
    8000280c:	0ff7f713          	zext.b	a4,a5
  if((scause & 0x8000000000000000L) &&
    80002810:	46a5                	li	a3,9
    80002812:	00d70c63          	beq	a4,a3,8000282a <devintr+0x30>
  } else if(scause == 0x8000000000000001L){
    80002816:	577d                	li	a4,-1
    80002818:	177e                	slli	a4,a4,0x3f
    8000281a:	0705                	addi	a4,a4,1
    return 0;
    8000281c:	4501                	li	a0,0
  } else if(scause == 0x8000000000000001L){
    8000281e:	06e78163          	beq	a5,a4,80002880 <devintr+0x86>
  }
}
    80002822:	60e2                	ld	ra,24(sp)
    80002824:	6442                	ld	s0,16(sp)
    80002826:	6105                	addi	sp,sp,32
    80002828:	8082                	ret
    8000282a:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000282c:	00003097          	auipc	ra,0x3
    80002830:	5c0080e7          	jalr	1472(ra) # 80005dec <plic_claim>
    80002834:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002836:	47a9                	li	a5,10
    80002838:	00f50963          	beq	a0,a5,8000284a <devintr+0x50>
    } else if(irq == VIRTIO0_IRQ){
    8000283c:	4785                	li	a5,1
    8000283e:	00f50b63          	beq	a0,a5,80002854 <devintr+0x5a>
    return 1;
    80002842:	4505                	li	a0,1
    } else if(irq){
    80002844:	ec89                	bnez	s1,8000285e <devintr+0x64>
    80002846:	64a2                	ld	s1,8(sp)
    80002848:	bfe9                	j	80002822 <devintr+0x28>
      uartintr();
    8000284a:	ffffe097          	auipc	ra,0xffffe
    8000284e:	1b2080e7          	jalr	434(ra) # 800009fc <uartintr>
    if(irq)
    80002852:	a839                	j	80002870 <devintr+0x76>
      virtio_disk_intr();
    80002854:	00004097          	auipc	ra,0x4
    80002858:	a8c080e7          	jalr	-1396(ra) # 800062e0 <virtio_disk_intr>
    if(irq)
    8000285c:	a811                	j	80002870 <devintr+0x76>
      printf("unexpected interrupt irq=%d\n", irq);
    8000285e:	85a6                	mv	a1,s1
    80002860:	00006517          	auipc	a0,0x6
    80002864:	a5050513          	addi	a0,a0,-1456 # 800082b0 <etext+0x2b0>
    80002868:	ffffe097          	auipc	ra,0xffffe
    8000286c:	d42080e7          	jalr	-702(ra) # 800005aa <printf>
      plic_complete(irq);
    80002870:	8526                	mv	a0,s1
    80002872:	00003097          	auipc	ra,0x3
    80002876:	59e080e7          	jalr	1438(ra) # 80005e10 <plic_complete>
    return 1;
    8000287a:	4505                	li	a0,1
    8000287c:	64a2                	ld	s1,8(sp)
    8000287e:	b755                	j	80002822 <devintr+0x28>
    if(cpuid() == 0){
    80002880:	fffff097          	auipc	ra,0xfffff
    80002884:	1b4080e7          	jalr	436(ra) # 80001a34 <cpuid>
    80002888:	c901                	beqz	a0,80002898 <devintr+0x9e>
  asm volatile("csrr %0, sip" : "=r" (x) );
    8000288a:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    8000288e:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80002890:	14479073          	csrw	sip,a5
    return 2;
    80002894:	4509                	li	a0,2
    80002896:	b771                	j	80002822 <devintr+0x28>
      clockintr();
    80002898:	00000097          	auipc	ra,0x0
    8000289c:	f1c080e7          	jalr	-228(ra) # 800027b4 <clockintr>
    800028a0:	b7ed                	j	8000288a <devintr+0x90>
}
    800028a2:	8082                	ret

00000000800028a4 <usertrap>:
{
    800028a4:	1101                	addi	sp,sp,-32
    800028a6:	ec06                	sd	ra,24(sp)
    800028a8:	e822                	sd	s0,16(sp)
    800028aa:	e426                	sd	s1,8(sp)
    800028ac:	e04a                	sd	s2,0(sp)
    800028ae:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028b0:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    800028b4:	1007f793          	andi	a5,a5,256
    800028b8:	e3b1                	bnez	a5,800028fc <usertrap+0x58>
  asm volatile("csrw stvec, %0" : : "r" (x));
    800028ba:	00003797          	auipc	a5,0x3
    800028be:	42678793          	addi	a5,a5,1062 # 80005ce0 <kernelvec>
    800028c2:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800028c6:	fffff097          	auipc	ra,0xfffff
    800028ca:	1a2080e7          	jalr	418(ra) # 80001a68 <myproc>
    800028ce:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800028d0:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800028d2:	14102773          	csrr	a4,sepc
    800028d6:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800028d8:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800028dc:	47a1                	li	a5,8
    800028de:	02f70763          	beq	a4,a5,8000290c <usertrap+0x68>
  } else if((which_dev = devintr()) != 0){
    800028e2:	00000097          	auipc	ra,0x0
    800028e6:	f18080e7          	jalr	-232(ra) # 800027fa <devintr>
    800028ea:	892a                	mv	s2,a0
    800028ec:	c151                	beqz	a0,80002970 <usertrap+0xcc>
  if(killed(p))
    800028ee:	8526                	mv	a0,s1
    800028f0:	00000097          	auipc	ra,0x0
    800028f4:	aca080e7          	jalr	-1334(ra) # 800023ba <killed>
    800028f8:	c929                	beqz	a0,8000294a <usertrap+0xa6>
    800028fa:	a099                	j	80002940 <usertrap+0x9c>
    panic("usertrap: not from user mode");
    800028fc:	00006517          	auipc	a0,0x6
    80002900:	9d450513          	addi	a0,a0,-1580 # 800082d0 <etext+0x2d0>
    80002904:	ffffe097          	auipc	ra,0xffffe
    80002908:	c5c080e7          	jalr	-932(ra) # 80000560 <panic>
    if(killed(p))
    8000290c:	00000097          	auipc	ra,0x0
    80002910:	aae080e7          	jalr	-1362(ra) # 800023ba <killed>
    80002914:	e921                	bnez	a0,80002964 <usertrap+0xc0>
    p->trapframe->epc += 4;
    80002916:	6cb8                	ld	a4,88(s1)
    80002918:	6f1c                	ld	a5,24(a4)
    8000291a:	0791                	addi	a5,a5,4
    8000291c:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000291e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002922:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002926:	10079073          	csrw	sstatus,a5
    syscall();
    8000292a:	00000097          	auipc	ra,0x0
    8000292e:	2cc080e7          	jalr	716(ra) # 80002bf6 <syscall>
  if(killed(p))
    80002932:	8526                	mv	a0,s1
    80002934:	00000097          	auipc	ra,0x0
    80002938:	a86080e7          	jalr	-1402(ra) # 800023ba <killed>
    8000293c:	c911                	beqz	a0,80002950 <usertrap+0xac>
    8000293e:	4901                	li	s2,0
    exit(-1);
    80002940:	557d                	li	a0,-1
    80002942:	00000097          	auipc	ra,0x0
    80002946:	904080e7          	jalr	-1788(ra) # 80002246 <exit>
  if(which_dev == 2)
    8000294a:	4789                	li	a5,2
    8000294c:	04f90f63          	beq	s2,a5,800029aa <usertrap+0x106>
  usertrapret();
    80002950:	00000097          	auipc	ra,0x0
    80002954:	dce080e7          	jalr	-562(ra) # 8000271e <usertrapret>
}
    80002958:	60e2                	ld	ra,24(sp)
    8000295a:	6442                	ld	s0,16(sp)
    8000295c:	64a2                	ld	s1,8(sp)
    8000295e:	6902                	ld	s2,0(sp)
    80002960:	6105                	addi	sp,sp,32
    80002962:	8082                	ret
      exit(-1);
    80002964:	557d                	li	a0,-1
    80002966:	00000097          	auipc	ra,0x0
    8000296a:	8e0080e7          	jalr	-1824(ra) # 80002246 <exit>
    8000296e:	b765                	j	80002916 <usertrap+0x72>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002970:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002974:	5890                	lw	a2,48(s1)
    80002976:	00006517          	auipc	a0,0x6
    8000297a:	97a50513          	addi	a0,a0,-1670 # 800082f0 <etext+0x2f0>
    8000297e:	ffffe097          	auipc	ra,0xffffe
    80002982:	c2c080e7          	jalr	-980(ra) # 800005aa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002986:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000298a:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    8000298e:	00006517          	auipc	a0,0x6
    80002992:	99250513          	addi	a0,a0,-1646 # 80008320 <etext+0x320>
    80002996:	ffffe097          	auipc	ra,0xffffe
    8000299a:	c14080e7          	jalr	-1004(ra) # 800005aa <printf>
    setkilled(p);
    8000299e:	8526                	mv	a0,s1
    800029a0:	00000097          	auipc	ra,0x0
    800029a4:	9ee080e7          	jalr	-1554(ra) # 8000238e <setkilled>
    800029a8:	b769                	j	80002932 <usertrap+0x8e>
    yield();
    800029aa:	fffff097          	auipc	ra,0xfffff
    800029ae:	72c080e7          	jalr	1836(ra) # 800020d6 <yield>
    800029b2:	bf79                	j	80002950 <usertrap+0xac>

00000000800029b4 <kerneltrap>:
{
    800029b4:	7179                	addi	sp,sp,-48
    800029b6:	f406                	sd	ra,40(sp)
    800029b8:	f022                	sd	s0,32(sp)
    800029ba:	ec26                	sd	s1,24(sp)
    800029bc:	e84a                	sd	s2,16(sp)
    800029be:	e44e                	sd	s3,8(sp)
    800029c0:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800029c2:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029c6:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    800029ca:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    800029ce:	1004f793          	andi	a5,s1,256
    800029d2:	cb85                	beqz	a5,80002a02 <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029d4:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029d8:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    800029da:	ef85                	bnez	a5,80002a12 <kerneltrap+0x5e>
  if((which_dev = devintr()) == 0){
    800029dc:	00000097          	auipc	ra,0x0
    800029e0:	e1e080e7          	jalr	-482(ra) # 800027fa <devintr>
    800029e4:	cd1d                	beqz	a0,80002a22 <kerneltrap+0x6e>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    800029e6:	4789                	li	a5,2
    800029e8:	06f50a63          	beq	a0,a5,80002a5c <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    800029ec:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800029f0:	10049073          	csrw	sstatus,s1
}
    800029f4:	70a2                	ld	ra,40(sp)
    800029f6:	7402                	ld	s0,32(sp)
    800029f8:	64e2                	ld	s1,24(sp)
    800029fa:	6942                	ld	s2,16(sp)
    800029fc:	69a2                	ld	s3,8(sp)
    800029fe:	6145                	addi	sp,sp,48
    80002a00:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002a02:	00006517          	auipc	a0,0x6
    80002a06:	93e50513          	addi	a0,a0,-1730 # 80008340 <etext+0x340>
    80002a0a:	ffffe097          	auipc	ra,0xffffe
    80002a0e:	b56080e7          	jalr	-1194(ra) # 80000560 <panic>
    panic("kerneltrap: interrupts enabled");
    80002a12:	00006517          	auipc	a0,0x6
    80002a16:	95650513          	addi	a0,a0,-1706 # 80008368 <etext+0x368>
    80002a1a:	ffffe097          	auipc	ra,0xffffe
    80002a1e:	b46080e7          	jalr	-1210(ra) # 80000560 <panic>
    printf("scause %p\n", scause);
    80002a22:	85ce                	mv	a1,s3
    80002a24:	00006517          	auipc	a0,0x6
    80002a28:	96450513          	addi	a0,a0,-1692 # 80008388 <etext+0x388>
    80002a2c:	ffffe097          	auipc	ra,0xffffe
    80002a30:	b7e080e7          	jalr	-1154(ra) # 800005aa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002a34:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002a38:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002a3c:	00006517          	auipc	a0,0x6
    80002a40:	95c50513          	addi	a0,a0,-1700 # 80008398 <etext+0x398>
    80002a44:	ffffe097          	auipc	ra,0xffffe
    80002a48:	b66080e7          	jalr	-1178(ra) # 800005aa <printf>
    panic("kerneltrap");
    80002a4c:	00006517          	auipc	a0,0x6
    80002a50:	96450513          	addi	a0,a0,-1692 # 800083b0 <etext+0x3b0>
    80002a54:	ffffe097          	auipc	ra,0xffffe
    80002a58:	b0c080e7          	jalr	-1268(ra) # 80000560 <panic>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002a5c:	fffff097          	auipc	ra,0xfffff
    80002a60:	00c080e7          	jalr	12(ra) # 80001a68 <myproc>
    80002a64:	d541                	beqz	a0,800029ec <kerneltrap+0x38>
    80002a66:	fffff097          	auipc	ra,0xfffff
    80002a6a:	002080e7          	jalr	2(ra) # 80001a68 <myproc>
    80002a6e:	4d18                	lw	a4,24(a0)
    80002a70:	4791                	li	a5,4
    80002a72:	f6f71de3          	bne	a4,a5,800029ec <kerneltrap+0x38>
    yield();
    80002a76:	fffff097          	auipc	ra,0xfffff
    80002a7a:	660080e7          	jalr	1632(ra) # 800020d6 <yield>
    80002a7e:	b7bd                	j	800029ec <kerneltrap+0x38>

0000000080002a80 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a80:	1101                	addi	sp,sp,-32
    80002a82:	ec06                	sd	ra,24(sp)
    80002a84:	e822                	sd	s0,16(sp)
    80002a86:	e426                	sd	s1,8(sp)
    80002a88:	1000                	addi	s0,sp,32
    80002a8a:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a8c:	fffff097          	auipc	ra,0xfffff
    80002a90:	fdc080e7          	jalr	-36(ra) # 80001a68 <myproc>
  switch (n) {
    80002a94:	4795                	li	a5,5
    80002a96:	0497e163          	bltu	a5,s1,80002ad8 <argraw+0x58>
    80002a9a:	048a                	slli	s1,s1,0x2
    80002a9c:	00006717          	auipc	a4,0x6
    80002aa0:	cd470713          	addi	a4,a4,-812 # 80008770 <states.0+0x30>
    80002aa4:	94ba                	add	s1,s1,a4
    80002aa6:	409c                	lw	a5,0(s1)
    80002aa8:	97ba                	add	a5,a5,a4
    80002aaa:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002aac:	6d3c                	ld	a5,88(a0)
    80002aae:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002ab0:	60e2                	ld	ra,24(sp)
    80002ab2:	6442                	ld	s0,16(sp)
    80002ab4:	64a2                	ld	s1,8(sp)
    80002ab6:	6105                	addi	sp,sp,32
    80002ab8:	8082                	ret
    return p->trapframe->a1;
    80002aba:	6d3c                	ld	a5,88(a0)
    80002abc:	7fa8                	ld	a0,120(a5)
    80002abe:	bfcd                	j	80002ab0 <argraw+0x30>
    return p->trapframe->a2;
    80002ac0:	6d3c                	ld	a5,88(a0)
    80002ac2:	63c8                	ld	a0,128(a5)
    80002ac4:	b7f5                	j	80002ab0 <argraw+0x30>
    return p->trapframe->a3;
    80002ac6:	6d3c                	ld	a5,88(a0)
    80002ac8:	67c8                	ld	a0,136(a5)
    80002aca:	b7dd                	j	80002ab0 <argraw+0x30>
    return p->trapframe->a4;
    80002acc:	6d3c                	ld	a5,88(a0)
    80002ace:	6bc8                	ld	a0,144(a5)
    80002ad0:	b7c5                	j	80002ab0 <argraw+0x30>
    return p->trapframe->a5;
    80002ad2:	6d3c                	ld	a5,88(a0)
    80002ad4:	6fc8                	ld	a0,152(a5)
    80002ad6:	bfe9                	j	80002ab0 <argraw+0x30>
  panic("argraw");
    80002ad8:	00006517          	auipc	a0,0x6
    80002adc:	8e850513          	addi	a0,a0,-1816 # 800083c0 <etext+0x3c0>
    80002ae0:	ffffe097          	auipc	ra,0xffffe
    80002ae4:	a80080e7          	jalr	-1408(ra) # 80000560 <panic>

0000000080002ae8 <fetchaddr>:
{
    80002ae8:	1101                	addi	sp,sp,-32
    80002aea:	ec06                	sd	ra,24(sp)
    80002aec:	e822                	sd	s0,16(sp)
    80002aee:	e426                	sd	s1,8(sp)
    80002af0:	e04a                	sd	s2,0(sp)
    80002af2:	1000                	addi	s0,sp,32
    80002af4:	84aa                	mv	s1,a0
    80002af6:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002af8:	fffff097          	auipc	ra,0xfffff
    80002afc:	f70080e7          	jalr	-144(ra) # 80001a68 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002b00:	653c                	ld	a5,72(a0)
    80002b02:	02f4f863          	bgeu	s1,a5,80002b32 <fetchaddr+0x4a>
    80002b06:	00848713          	addi	a4,s1,8
    80002b0a:	02e7e663          	bltu	a5,a4,80002b36 <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002b0e:	46a1                	li	a3,8
    80002b10:	8626                	mv	a2,s1
    80002b12:	85ca                	mv	a1,s2
    80002b14:	6928                	ld	a0,80(a0)
    80002b16:	fffff097          	auipc	ra,0xfffff
    80002b1a:	c86080e7          	jalr	-890(ra) # 8000179c <copyin>
    80002b1e:	00a03533          	snez	a0,a0
    80002b22:	40a0053b          	negw	a0,a0
}
    80002b26:	60e2                	ld	ra,24(sp)
    80002b28:	6442                	ld	s0,16(sp)
    80002b2a:	64a2                	ld	s1,8(sp)
    80002b2c:	6902                	ld	s2,0(sp)
    80002b2e:	6105                	addi	sp,sp,32
    80002b30:	8082                	ret
    return -1;
    80002b32:	557d                	li	a0,-1
    80002b34:	bfcd                	j	80002b26 <fetchaddr+0x3e>
    80002b36:	557d                	li	a0,-1
    80002b38:	b7fd                	j	80002b26 <fetchaddr+0x3e>

0000000080002b3a <fetchstr>:
{
    80002b3a:	7179                	addi	sp,sp,-48
    80002b3c:	f406                	sd	ra,40(sp)
    80002b3e:	f022                	sd	s0,32(sp)
    80002b40:	ec26                	sd	s1,24(sp)
    80002b42:	e84a                	sd	s2,16(sp)
    80002b44:	e44e                	sd	s3,8(sp)
    80002b46:	1800                	addi	s0,sp,48
    80002b48:	892a                	mv	s2,a0
    80002b4a:	84ae                	mv	s1,a1
    80002b4c:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002b4e:	fffff097          	auipc	ra,0xfffff
    80002b52:	f1a080e7          	jalr	-230(ra) # 80001a68 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002b56:	86ce                	mv	a3,s3
    80002b58:	864a                	mv	a2,s2
    80002b5a:	85a6                	mv	a1,s1
    80002b5c:	6928                	ld	a0,80(a0)
    80002b5e:	fffff097          	auipc	ra,0xfffff
    80002b62:	ccc080e7          	jalr	-820(ra) # 8000182a <copyinstr>
    80002b66:	00054e63          	bltz	a0,80002b82 <fetchstr+0x48>
  return strlen(buf);
    80002b6a:	8526                	mv	a0,s1
    80002b6c:	ffffe097          	auipc	ra,0xffffe
    80002b70:	356080e7          	jalr	854(ra) # 80000ec2 <strlen>
}
    80002b74:	70a2                	ld	ra,40(sp)
    80002b76:	7402                	ld	s0,32(sp)
    80002b78:	64e2                	ld	s1,24(sp)
    80002b7a:	6942                	ld	s2,16(sp)
    80002b7c:	69a2                	ld	s3,8(sp)
    80002b7e:	6145                	addi	sp,sp,48
    80002b80:	8082                	ret
    return -1;
    80002b82:	557d                	li	a0,-1
    80002b84:	bfc5                	j	80002b74 <fetchstr+0x3a>

0000000080002b86 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002b86:	1101                	addi	sp,sp,-32
    80002b88:	ec06                	sd	ra,24(sp)
    80002b8a:	e822                	sd	s0,16(sp)
    80002b8c:	e426                	sd	s1,8(sp)
    80002b8e:	1000                	addi	s0,sp,32
    80002b90:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b92:	00000097          	auipc	ra,0x0
    80002b96:	eee080e7          	jalr	-274(ra) # 80002a80 <argraw>
    80002b9a:	c088                	sw	a0,0(s1)
}
    80002b9c:	60e2                	ld	ra,24(sp)
    80002b9e:	6442                	ld	s0,16(sp)
    80002ba0:	64a2                	ld	s1,8(sp)
    80002ba2:	6105                	addi	sp,sp,32
    80002ba4:	8082                	ret

0000000080002ba6 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002ba6:	1101                	addi	sp,sp,-32
    80002ba8:	ec06                	sd	ra,24(sp)
    80002baa:	e822                	sd	s0,16(sp)
    80002bac:	e426                	sd	s1,8(sp)
    80002bae:	1000                	addi	s0,sp,32
    80002bb0:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002bb2:	00000097          	auipc	ra,0x0
    80002bb6:	ece080e7          	jalr	-306(ra) # 80002a80 <argraw>
    80002bba:	e088                	sd	a0,0(s1)
}
    80002bbc:	60e2                	ld	ra,24(sp)
    80002bbe:	6442                	ld	s0,16(sp)
    80002bc0:	64a2                	ld	s1,8(sp)
    80002bc2:	6105                	addi	sp,sp,32
    80002bc4:	8082                	ret

0000000080002bc6 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002bc6:	1101                	addi	sp,sp,-32
    80002bc8:	ec06                	sd	ra,24(sp)
    80002bca:	e822                	sd	s0,16(sp)
    80002bcc:	e426                	sd	s1,8(sp)
    80002bce:	e04a                	sd	s2,0(sp)
    80002bd0:	1000                	addi	s0,sp,32
    80002bd2:	84ae                	mv	s1,a1
    80002bd4:	8932                	mv	s2,a2
  *ip = argraw(n);
    80002bd6:	00000097          	auipc	ra,0x0
    80002bda:	eaa080e7          	jalr	-342(ra) # 80002a80 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002bde:	864a                	mv	a2,s2
    80002be0:	85a6                	mv	a1,s1
    80002be2:	00000097          	auipc	ra,0x0
    80002be6:	f58080e7          	jalr	-168(ra) # 80002b3a <fetchstr>
}
    80002bea:	60e2                	ld	ra,24(sp)
    80002bec:	6442                	ld	s0,16(sp)
    80002bee:	64a2                	ld	s1,8(sp)
    80002bf0:	6902                	ld	s2,0(sp)
    80002bf2:	6105                	addi	sp,sp,32
    80002bf4:	8082                	ret

0000000080002bf6 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    80002bf6:	1101                	addi	sp,sp,-32
    80002bf8:	ec06                	sd	ra,24(sp)
    80002bfa:	e822                	sd	s0,16(sp)
    80002bfc:	e426                	sd	s1,8(sp)
    80002bfe:	e04a                	sd	s2,0(sp)
    80002c00:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002c02:	fffff097          	auipc	ra,0xfffff
    80002c06:	e66080e7          	jalr	-410(ra) # 80001a68 <myproc>
    80002c0a:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002c0c:	05853903          	ld	s2,88(a0)
    80002c10:	0a893783          	ld	a5,168(s2)
    80002c14:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002c18:	37fd                	addiw	a5,a5,-1
    80002c1a:	4751                	li	a4,20
    80002c1c:	00f76f63          	bltu	a4,a5,80002c3a <syscall+0x44>
    80002c20:	00369713          	slli	a4,a3,0x3
    80002c24:	00006797          	auipc	a5,0x6
    80002c28:	b6478793          	addi	a5,a5,-1180 # 80008788 <syscalls>
    80002c2c:	97ba                	add	a5,a5,a4
    80002c2e:	639c                	ld	a5,0(a5)
    80002c30:	c789                	beqz	a5,80002c3a <syscall+0x44>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002c32:	9782                	jalr	a5
    80002c34:	06a93823          	sd	a0,112(s2)
    80002c38:	a839                	j	80002c56 <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002c3a:	15848613          	addi	a2,s1,344
    80002c3e:	588c                	lw	a1,48(s1)
    80002c40:	00005517          	auipc	a0,0x5
    80002c44:	78850513          	addi	a0,a0,1928 # 800083c8 <etext+0x3c8>
    80002c48:	ffffe097          	auipc	ra,0xffffe
    80002c4c:	962080e7          	jalr	-1694(ra) # 800005aa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002c50:	6cbc                	ld	a5,88(s1)
    80002c52:	577d                	li	a4,-1
    80002c54:	fbb8                	sd	a4,112(a5)
  }
}
    80002c56:	60e2                	ld	ra,24(sp)
    80002c58:	6442                	ld	s0,16(sp)
    80002c5a:	64a2                	ld	s1,8(sp)
    80002c5c:	6902                	ld	s2,0(sp)
    80002c5e:	6105                	addi	sp,sp,32
    80002c60:	8082                	ret

0000000080002c62 <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    80002c62:	1101                	addi	sp,sp,-32
    80002c64:	ec06                	sd	ra,24(sp)
    80002c66:	e822                	sd	s0,16(sp)
    80002c68:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002c6a:	fec40593          	addi	a1,s0,-20
    80002c6e:	4501                	li	a0,0
    80002c70:	00000097          	auipc	ra,0x0
    80002c74:	f16080e7          	jalr	-234(ra) # 80002b86 <argint>
  exit(n);
    80002c78:	fec42503          	lw	a0,-20(s0)
    80002c7c:	fffff097          	auipc	ra,0xfffff
    80002c80:	5ca080e7          	jalr	1482(ra) # 80002246 <exit>
  return 0;  // not reached
}
    80002c84:	4501                	li	a0,0
    80002c86:	60e2                	ld	ra,24(sp)
    80002c88:	6442                	ld	s0,16(sp)
    80002c8a:	6105                	addi	sp,sp,32
    80002c8c:	8082                	ret

0000000080002c8e <sys_getpid>:

uint64
sys_getpid(void)
{
    80002c8e:	1141                	addi	sp,sp,-16
    80002c90:	e406                	sd	ra,8(sp)
    80002c92:	e022                	sd	s0,0(sp)
    80002c94:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002c96:	fffff097          	auipc	ra,0xfffff
    80002c9a:	dd2080e7          	jalr	-558(ra) # 80001a68 <myproc>
}
    80002c9e:	5908                	lw	a0,48(a0)
    80002ca0:	60a2                	ld	ra,8(sp)
    80002ca2:	6402                	ld	s0,0(sp)
    80002ca4:	0141                	addi	sp,sp,16
    80002ca6:	8082                	ret

0000000080002ca8 <sys_fork>:

uint64
sys_fork(void)
{
    80002ca8:	1141                	addi	sp,sp,-16
    80002caa:	e406                	sd	ra,8(sp)
    80002cac:	e022                	sd	s0,0(sp)
    80002cae:	0800                	addi	s0,sp,16
  return fork();
    80002cb0:	fffff097          	auipc	ra,0xfffff
    80002cb4:	16e080e7          	jalr	366(ra) # 80001e1e <fork>
}
    80002cb8:	60a2                	ld	ra,8(sp)
    80002cba:	6402                	ld	s0,0(sp)
    80002cbc:	0141                	addi	sp,sp,16
    80002cbe:	8082                	ret

0000000080002cc0 <sys_wait>:

uint64
sys_wait(void)
{
    80002cc0:	1101                	addi	sp,sp,-32
    80002cc2:	ec06                	sd	ra,24(sp)
    80002cc4:	e822                	sd	s0,16(sp)
    80002cc6:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002cc8:	fe840593          	addi	a1,s0,-24
    80002ccc:	4501                	li	a0,0
    80002cce:	00000097          	auipc	ra,0x0
    80002cd2:	ed8080e7          	jalr	-296(ra) # 80002ba6 <argaddr>
  return wait(p);
    80002cd6:	fe843503          	ld	a0,-24(s0)
    80002cda:	fffff097          	auipc	ra,0xfffff
    80002cde:	712080e7          	jalr	1810(ra) # 800023ec <wait>
}
    80002ce2:	60e2                	ld	ra,24(sp)
    80002ce4:	6442                	ld	s0,16(sp)
    80002ce6:	6105                	addi	sp,sp,32
    80002ce8:	8082                	ret

0000000080002cea <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002cea:	7179                	addi	sp,sp,-48
    80002cec:	f406                	sd	ra,40(sp)
    80002cee:	f022                	sd	s0,32(sp)
    80002cf0:	ec26                	sd	s1,24(sp)
    80002cf2:	1800                	addi	s0,sp,48
  uint64 addr;
  int n;

  argint(0, &n);
    80002cf4:	fdc40593          	addi	a1,s0,-36
    80002cf8:	4501                	li	a0,0
    80002cfa:	00000097          	auipc	ra,0x0
    80002cfe:	e8c080e7          	jalr	-372(ra) # 80002b86 <argint>
  addr = myproc()->sz;
    80002d02:	fffff097          	auipc	ra,0xfffff
    80002d06:	d66080e7          	jalr	-666(ra) # 80001a68 <myproc>
    80002d0a:	6524                	ld	s1,72(a0)
  if(growproc(n) < 0)
    80002d0c:	fdc42503          	lw	a0,-36(s0)
    80002d10:	fffff097          	auipc	ra,0xfffff
    80002d14:	0b2080e7          	jalr	178(ra) # 80001dc2 <growproc>
    80002d18:	00054863          	bltz	a0,80002d28 <sys_sbrk+0x3e>
    return -1;
  return addr;
}
    80002d1c:	8526                	mv	a0,s1
    80002d1e:	70a2                	ld	ra,40(sp)
    80002d20:	7402                	ld	s0,32(sp)
    80002d22:	64e2                	ld	s1,24(sp)
    80002d24:	6145                	addi	sp,sp,48
    80002d26:	8082                	ret
    return -1;
    80002d28:	54fd                	li	s1,-1
    80002d2a:	bfcd                	j	80002d1c <sys_sbrk+0x32>

0000000080002d2c <sys_sleep>:

uint64
sys_sleep(void)
{
    80002d2c:	7139                	addi	sp,sp,-64
    80002d2e:	fc06                	sd	ra,56(sp)
    80002d30:	f822                	sd	s0,48(sp)
    80002d32:	f04a                	sd	s2,32(sp)
    80002d34:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002d36:	fcc40593          	addi	a1,s0,-52
    80002d3a:	4501                	li	a0,0
    80002d3c:	00000097          	auipc	ra,0x0
    80002d40:	e4a080e7          	jalr	-438(ra) # 80002b86 <argint>
  acquire(&tickslock);
    80002d44:	00014517          	auipc	a0,0x14
    80002d48:	c1c50513          	addi	a0,a0,-996 # 80016960 <tickslock>
    80002d4c:	ffffe097          	auipc	ra,0xffffe
    80002d50:	ef2080e7          	jalr	-270(ra) # 80000c3e <acquire>
  ticks0 = ticks;
    80002d54:	00006917          	auipc	s2,0x6
    80002d58:	b6c92903          	lw	s2,-1172(s2) # 800088c0 <ticks>
  while(ticks - ticks0 < n){
    80002d5c:	fcc42783          	lw	a5,-52(s0)
    80002d60:	c3b9                	beqz	a5,80002da6 <sys_sleep+0x7a>
    80002d62:	f426                	sd	s1,40(sp)
    80002d64:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002d66:	00014997          	auipc	s3,0x14
    80002d6a:	bfa98993          	addi	s3,s3,-1030 # 80016960 <tickslock>
    80002d6e:	00006497          	auipc	s1,0x6
    80002d72:	b5248493          	addi	s1,s1,-1198 # 800088c0 <ticks>
    if(killed(myproc())){
    80002d76:	fffff097          	auipc	ra,0xfffff
    80002d7a:	cf2080e7          	jalr	-782(ra) # 80001a68 <myproc>
    80002d7e:	fffff097          	auipc	ra,0xfffff
    80002d82:	63c080e7          	jalr	1596(ra) # 800023ba <killed>
    80002d86:	ed15                	bnez	a0,80002dc2 <sys_sleep+0x96>
    sleep(&ticks, &tickslock);
    80002d88:	85ce                	mv	a1,s3
    80002d8a:	8526                	mv	a0,s1
    80002d8c:	fffff097          	auipc	ra,0xfffff
    80002d90:	386080e7          	jalr	902(ra) # 80002112 <sleep>
  while(ticks - ticks0 < n){
    80002d94:	409c                	lw	a5,0(s1)
    80002d96:	412787bb          	subw	a5,a5,s2
    80002d9a:	fcc42703          	lw	a4,-52(s0)
    80002d9e:	fce7ece3          	bltu	a5,a4,80002d76 <sys_sleep+0x4a>
    80002da2:	74a2                	ld	s1,40(sp)
    80002da4:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002da6:	00014517          	auipc	a0,0x14
    80002daa:	bba50513          	addi	a0,a0,-1094 # 80016960 <tickslock>
    80002dae:	ffffe097          	auipc	ra,0xffffe
    80002db2:	f40080e7          	jalr	-192(ra) # 80000cee <release>
  return 0;
    80002db6:	4501                	li	a0,0
}
    80002db8:	70e2                	ld	ra,56(sp)
    80002dba:	7442                	ld	s0,48(sp)
    80002dbc:	7902                	ld	s2,32(sp)
    80002dbe:	6121                	addi	sp,sp,64
    80002dc0:	8082                	ret
      release(&tickslock);
    80002dc2:	00014517          	auipc	a0,0x14
    80002dc6:	b9e50513          	addi	a0,a0,-1122 # 80016960 <tickslock>
    80002dca:	ffffe097          	auipc	ra,0xffffe
    80002dce:	f24080e7          	jalr	-220(ra) # 80000cee <release>
      return -1;
    80002dd2:	557d                	li	a0,-1
    80002dd4:	74a2                	ld	s1,40(sp)
    80002dd6:	69e2                	ld	s3,24(sp)
    80002dd8:	b7c5                	j	80002db8 <sys_sleep+0x8c>

0000000080002dda <sys_kill>:

uint64
sys_kill(void)
{
    80002dda:	1101                	addi	sp,sp,-32
    80002ddc:	ec06                	sd	ra,24(sp)
    80002dde:	e822                	sd	s0,16(sp)
    80002de0:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002de2:	fec40593          	addi	a1,s0,-20
    80002de6:	4501                	li	a0,0
    80002de8:	00000097          	auipc	ra,0x0
    80002dec:	d9e080e7          	jalr	-610(ra) # 80002b86 <argint>
  return kill(pid);
    80002df0:	fec42503          	lw	a0,-20(s0)
    80002df4:	fffff097          	auipc	ra,0xfffff
    80002df8:	528080e7          	jalr	1320(ra) # 8000231c <kill>
}
    80002dfc:	60e2                	ld	ra,24(sp)
    80002dfe:	6442                	ld	s0,16(sp)
    80002e00:	6105                	addi	sp,sp,32
    80002e02:	8082                	ret

0000000080002e04 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002e04:	1101                	addi	sp,sp,-32
    80002e06:	ec06                	sd	ra,24(sp)
    80002e08:	e822                	sd	s0,16(sp)
    80002e0a:	e426                	sd	s1,8(sp)
    80002e0c:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002e0e:	00014517          	auipc	a0,0x14
    80002e12:	b5250513          	addi	a0,a0,-1198 # 80016960 <tickslock>
    80002e16:	ffffe097          	auipc	ra,0xffffe
    80002e1a:	e28080e7          	jalr	-472(ra) # 80000c3e <acquire>
  xticks = ticks;
    80002e1e:	00006497          	auipc	s1,0x6
    80002e22:	aa24a483          	lw	s1,-1374(s1) # 800088c0 <ticks>
  release(&tickslock);
    80002e26:	00014517          	auipc	a0,0x14
    80002e2a:	b3a50513          	addi	a0,a0,-1222 # 80016960 <tickslock>
    80002e2e:	ffffe097          	auipc	ra,0xffffe
    80002e32:	ec0080e7          	jalr	-320(ra) # 80000cee <release>
  return xticks;
}
    80002e36:	02049513          	slli	a0,s1,0x20
    80002e3a:	9101                	srli	a0,a0,0x20
    80002e3c:	60e2                	ld	ra,24(sp)
    80002e3e:	6442                	ld	s0,16(sp)
    80002e40:	64a2                	ld	s1,8(sp)
    80002e42:	6105                	addi	sp,sp,32
    80002e44:	8082                	ret

0000000080002e46 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002e46:	7179                	addi	sp,sp,-48
    80002e48:	f406                	sd	ra,40(sp)
    80002e4a:	f022                	sd	s0,32(sp)
    80002e4c:	ec26                	sd	s1,24(sp)
    80002e4e:	e84a                	sd	s2,16(sp)
    80002e50:	e44e                	sd	s3,8(sp)
    80002e52:	e052                	sd	s4,0(sp)
    80002e54:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002e56:	00005597          	auipc	a1,0x5
    80002e5a:	59258593          	addi	a1,a1,1426 # 800083e8 <etext+0x3e8>
    80002e5e:	00014517          	auipc	a0,0x14
    80002e62:	b1a50513          	addi	a0,a0,-1254 # 80016978 <bcache>
    80002e66:	ffffe097          	auipc	ra,0xffffe
    80002e6a:	d44080e7          	jalr	-700(ra) # 80000baa <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002e6e:	0001c797          	auipc	a5,0x1c
    80002e72:	b0a78793          	addi	a5,a5,-1270 # 8001e978 <bcache+0x8000>
    80002e76:	0001c717          	auipc	a4,0x1c
    80002e7a:	d6a70713          	addi	a4,a4,-662 # 8001ebe0 <bcache+0x8268>
    80002e7e:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002e82:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002e86:	00014497          	auipc	s1,0x14
    80002e8a:	b0a48493          	addi	s1,s1,-1270 # 80016990 <bcache+0x18>
    b->next = bcache.head.next;
    80002e8e:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002e90:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002e92:	00005a17          	auipc	s4,0x5
    80002e96:	55ea0a13          	addi	s4,s4,1374 # 800083f0 <etext+0x3f0>
    b->next = bcache.head.next;
    80002e9a:	2b893783          	ld	a5,696(s2)
    80002e9e:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002ea0:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002ea4:	85d2                	mv	a1,s4
    80002ea6:	01048513          	addi	a0,s1,16
    80002eaa:	00001097          	auipc	ra,0x1
    80002eae:	4e4080e7          	jalr	1252(ra) # 8000438e <initsleeplock>
    bcache.head.next->prev = b;
    80002eb2:	2b893783          	ld	a5,696(s2)
    80002eb6:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002eb8:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002ebc:	45848493          	addi	s1,s1,1112
    80002ec0:	fd349de3          	bne	s1,s3,80002e9a <binit+0x54>
  }
}
    80002ec4:	70a2                	ld	ra,40(sp)
    80002ec6:	7402                	ld	s0,32(sp)
    80002ec8:	64e2                	ld	s1,24(sp)
    80002eca:	6942                	ld	s2,16(sp)
    80002ecc:	69a2                	ld	s3,8(sp)
    80002ece:	6a02                	ld	s4,0(sp)
    80002ed0:	6145                	addi	sp,sp,48
    80002ed2:	8082                	ret

0000000080002ed4 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002ed4:	7179                	addi	sp,sp,-48
    80002ed6:	f406                	sd	ra,40(sp)
    80002ed8:	f022                	sd	s0,32(sp)
    80002eda:	ec26                	sd	s1,24(sp)
    80002edc:	e84a                	sd	s2,16(sp)
    80002ede:	e44e                	sd	s3,8(sp)
    80002ee0:	1800                	addi	s0,sp,48
    80002ee2:	892a                	mv	s2,a0
    80002ee4:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002ee6:	00014517          	auipc	a0,0x14
    80002eea:	a9250513          	addi	a0,a0,-1390 # 80016978 <bcache>
    80002eee:	ffffe097          	auipc	ra,0xffffe
    80002ef2:	d50080e7          	jalr	-688(ra) # 80000c3e <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002ef6:	0001c497          	auipc	s1,0x1c
    80002efa:	d3a4b483          	ld	s1,-710(s1) # 8001ec30 <bcache+0x82b8>
    80002efe:	0001c797          	auipc	a5,0x1c
    80002f02:	ce278793          	addi	a5,a5,-798 # 8001ebe0 <bcache+0x8268>
    80002f06:	02f48f63          	beq	s1,a5,80002f44 <bread+0x70>
    80002f0a:	873e                	mv	a4,a5
    80002f0c:	a021                	j	80002f14 <bread+0x40>
    80002f0e:	68a4                	ld	s1,80(s1)
    80002f10:	02e48a63          	beq	s1,a4,80002f44 <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    80002f14:	449c                	lw	a5,8(s1)
    80002f16:	ff279ce3          	bne	a5,s2,80002f0e <bread+0x3a>
    80002f1a:	44dc                	lw	a5,12(s1)
    80002f1c:	ff3799e3          	bne	a5,s3,80002f0e <bread+0x3a>
      b->refcnt++;
    80002f20:	40bc                	lw	a5,64(s1)
    80002f22:	2785                	addiw	a5,a5,1
    80002f24:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f26:	00014517          	auipc	a0,0x14
    80002f2a:	a5250513          	addi	a0,a0,-1454 # 80016978 <bcache>
    80002f2e:	ffffe097          	auipc	ra,0xffffe
    80002f32:	dc0080e7          	jalr	-576(ra) # 80000cee <release>
      acquiresleep(&b->lock);
    80002f36:	01048513          	addi	a0,s1,16
    80002f3a:	00001097          	auipc	ra,0x1
    80002f3e:	48e080e7          	jalr	1166(ra) # 800043c8 <acquiresleep>
      return b;
    80002f42:	a8b9                	j	80002fa0 <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002f44:	0001c497          	auipc	s1,0x1c
    80002f48:	ce44b483          	ld	s1,-796(s1) # 8001ec28 <bcache+0x82b0>
    80002f4c:	0001c797          	auipc	a5,0x1c
    80002f50:	c9478793          	addi	a5,a5,-876 # 8001ebe0 <bcache+0x8268>
    80002f54:	00f48863          	beq	s1,a5,80002f64 <bread+0x90>
    80002f58:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002f5a:	40bc                	lw	a5,64(s1)
    80002f5c:	cf81                	beqz	a5,80002f74 <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002f5e:	64a4                	ld	s1,72(s1)
    80002f60:	fee49de3          	bne	s1,a4,80002f5a <bread+0x86>
  panic("bget: no buffers");
    80002f64:	00005517          	auipc	a0,0x5
    80002f68:	49450513          	addi	a0,a0,1172 # 800083f8 <etext+0x3f8>
    80002f6c:	ffffd097          	auipc	ra,0xffffd
    80002f70:	5f4080e7          	jalr	1524(ra) # 80000560 <panic>
      b->dev = dev;
    80002f74:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002f78:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002f7c:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002f80:	4785                	li	a5,1
    80002f82:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f84:	00014517          	auipc	a0,0x14
    80002f88:	9f450513          	addi	a0,a0,-1548 # 80016978 <bcache>
    80002f8c:	ffffe097          	auipc	ra,0xffffe
    80002f90:	d62080e7          	jalr	-670(ra) # 80000cee <release>
      acquiresleep(&b->lock);
    80002f94:	01048513          	addi	a0,s1,16
    80002f98:	00001097          	auipc	ra,0x1
    80002f9c:	430080e7          	jalr	1072(ra) # 800043c8 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002fa0:	409c                	lw	a5,0(s1)
    80002fa2:	cb89                	beqz	a5,80002fb4 <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002fa4:	8526                	mv	a0,s1
    80002fa6:	70a2                	ld	ra,40(sp)
    80002fa8:	7402                	ld	s0,32(sp)
    80002faa:	64e2                	ld	s1,24(sp)
    80002fac:	6942                	ld	s2,16(sp)
    80002fae:	69a2                	ld	s3,8(sp)
    80002fb0:	6145                	addi	sp,sp,48
    80002fb2:	8082                	ret
    virtio_disk_rw(b, 0);
    80002fb4:	4581                	li	a1,0
    80002fb6:	8526                	mv	a0,s1
    80002fb8:	00003097          	auipc	ra,0x3
    80002fbc:	100080e7          	jalr	256(ra) # 800060b8 <virtio_disk_rw>
    b->valid = 1;
    80002fc0:	4785                	li	a5,1
    80002fc2:	c09c                	sw	a5,0(s1)
  return b;
    80002fc4:	b7c5                	j	80002fa4 <bread+0xd0>

0000000080002fc6 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002fc6:	1101                	addi	sp,sp,-32
    80002fc8:	ec06                	sd	ra,24(sp)
    80002fca:	e822                	sd	s0,16(sp)
    80002fcc:	e426                	sd	s1,8(sp)
    80002fce:	1000                	addi	s0,sp,32
    80002fd0:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002fd2:	0541                	addi	a0,a0,16
    80002fd4:	00001097          	auipc	ra,0x1
    80002fd8:	48e080e7          	jalr	1166(ra) # 80004462 <holdingsleep>
    80002fdc:	cd01                	beqz	a0,80002ff4 <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002fde:	4585                	li	a1,1
    80002fe0:	8526                	mv	a0,s1
    80002fe2:	00003097          	auipc	ra,0x3
    80002fe6:	0d6080e7          	jalr	214(ra) # 800060b8 <virtio_disk_rw>
}
    80002fea:	60e2                	ld	ra,24(sp)
    80002fec:	6442                	ld	s0,16(sp)
    80002fee:	64a2                	ld	s1,8(sp)
    80002ff0:	6105                	addi	sp,sp,32
    80002ff2:	8082                	ret
    panic("bwrite");
    80002ff4:	00005517          	auipc	a0,0x5
    80002ff8:	41c50513          	addi	a0,a0,1052 # 80008410 <etext+0x410>
    80002ffc:	ffffd097          	auipc	ra,0xffffd
    80003000:	564080e7          	jalr	1380(ra) # 80000560 <panic>

0000000080003004 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003004:	1101                	addi	sp,sp,-32
    80003006:	ec06                	sd	ra,24(sp)
    80003008:	e822                	sd	s0,16(sp)
    8000300a:	e426                	sd	s1,8(sp)
    8000300c:	e04a                	sd	s2,0(sp)
    8000300e:	1000                	addi	s0,sp,32
    80003010:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003012:	01050913          	addi	s2,a0,16
    80003016:	854a                	mv	a0,s2
    80003018:	00001097          	auipc	ra,0x1
    8000301c:	44a080e7          	jalr	1098(ra) # 80004462 <holdingsleep>
    80003020:	c535                	beqz	a0,8000308c <brelse+0x88>
    panic("brelse");

  releasesleep(&b->lock);
    80003022:	854a                	mv	a0,s2
    80003024:	00001097          	auipc	ra,0x1
    80003028:	3fa080e7          	jalr	1018(ra) # 8000441e <releasesleep>

  acquire(&bcache.lock);
    8000302c:	00014517          	auipc	a0,0x14
    80003030:	94c50513          	addi	a0,a0,-1716 # 80016978 <bcache>
    80003034:	ffffe097          	auipc	ra,0xffffe
    80003038:	c0a080e7          	jalr	-1014(ra) # 80000c3e <acquire>
  b->refcnt--;
    8000303c:	40bc                	lw	a5,64(s1)
    8000303e:	37fd                	addiw	a5,a5,-1
    80003040:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003042:	e79d                	bnez	a5,80003070 <brelse+0x6c>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003044:	68b8                	ld	a4,80(s1)
    80003046:	64bc                	ld	a5,72(s1)
    80003048:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    8000304a:	68b8                	ld	a4,80(s1)
    8000304c:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    8000304e:	0001c797          	auipc	a5,0x1c
    80003052:	92a78793          	addi	a5,a5,-1750 # 8001e978 <bcache+0x8000>
    80003056:	2b87b703          	ld	a4,696(a5)
    8000305a:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    8000305c:	0001c717          	auipc	a4,0x1c
    80003060:	b8470713          	addi	a4,a4,-1148 # 8001ebe0 <bcache+0x8268>
    80003064:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003066:	2b87b703          	ld	a4,696(a5)
    8000306a:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    8000306c:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80003070:	00014517          	auipc	a0,0x14
    80003074:	90850513          	addi	a0,a0,-1784 # 80016978 <bcache>
    80003078:	ffffe097          	auipc	ra,0xffffe
    8000307c:	c76080e7          	jalr	-906(ra) # 80000cee <release>
}
    80003080:	60e2                	ld	ra,24(sp)
    80003082:	6442                	ld	s0,16(sp)
    80003084:	64a2                	ld	s1,8(sp)
    80003086:	6902                	ld	s2,0(sp)
    80003088:	6105                	addi	sp,sp,32
    8000308a:	8082                	ret
    panic("brelse");
    8000308c:	00005517          	auipc	a0,0x5
    80003090:	38c50513          	addi	a0,a0,908 # 80008418 <etext+0x418>
    80003094:	ffffd097          	auipc	ra,0xffffd
    80003098:	4cc080e7          	jalr	1228(ra) # 80000560 <panic>

000000008000309c <bpin>:

void
bpin(struct buf *b) {
    8000309c:	1101                	addi	sp,sp,-32
    8000309e:	ec06                	sd	ra,24(sp)
    800030a0:	e822                	sd	s0,16(sp)
    800030a2:	e426                	sd	s1,8(sp)
    800030a4:	1000                	addi	s0,sp,32
    800030a6:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800030a8:	00014517          	auipc	a0,0x14
    800030ac:	8d050513          	addi	a0,a0,-1840 # 80016978 <bcache>
    800030b0:	ffffe097          	auipc	ra,0xffffe
    800030b4:	b8e080e7          	jalr	-1138(ra) # 80000c3e <acquire>
  b->refcnt++;
    800030b8:	40bc                	lw	a5,64(s1)
    800030ba:	2785                	addiw	a5,a5,1
    800030bc:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800030be:	00014517          	auipc	a0,0x14
    800030c2:	8ba50513          	addi	a0,a0,-1862 # 80016978 <bcache>
    800030c6:	ffffe097          	auipc	ra,0xffffe
    800030ca:	c28080e7          	jalr	-984(ra) # 80000cee <release>
}
    800030ce:	60e2                	ld	ra,24(sp)
    800030d0:	6442                	ld	s0,16(sp)
    800030d2:	64a2                	ld	s1,8(sp)
    800030d4:	6105                	addi	sp,sp,32
    800030d6:	8082                	ret

00000000800030d8 <bunpin>:

void
bunpin(struct buf *b) {
    800030d8:	1101                	addi	sp,sp,-32
    800030da:	ec06                	sd	ra,24(sp)
    800030dc:	e822                	sd	s0,16(sp)
    800030de:	e426                	sd	s1,8(sp)
    800030e0:	1000                	addi	s0,sp,32
    800030e2:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800030e4:	00014517          	auipc	a0,0x14
    800030e8:	89450513          	addi	a0,a0,-1900 # 80016978 <bcache>
    800030ec:	ffffe097          	auipc	ra,0xffffe
    800030f0:	b52080e7          	jalr	-1198(ra) # 80000c3e <acquire>
  b->refcnt--;
    800030f4:	40bc                	lw	a5,64(s1)
    800030f6:	37fd                	addiw	a5,a5,-1
    800030f8:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800030fa:	00014517          	auipc	a0,0x14
    800030fe:	87e50513          	addi	a0,a0,-1922 # 80016978 <bcache>
    80003102:	ffffe097          	auipc	ra,0xffffe
    80003106:	bec080e7          	jalr	-1044(ra) # 80000cee <release>
}
    8000310a:	60e2                	ld	ra,24(sp)
    8000310c:	6442                	ld	s0,16(sp)
    8000310e:	64a2                	ld	s1,8(sp)
    80003110:	6105                	addi	sp,sp,32
    80003112:	8082                	ret

0000000080003114 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003114:	1101                	addi	sp,sp,-32
    80003116:	ec06                	sd	ra,24(sp)
    80003118:	e822                	sd	s0,16(sp)
    8000311a:	e426                	sd	s1,8(sp)
    8000311c:	e04a                	sd	s2,0(sp)
    8000311e:	1000                	addi	s0,sp,32
    80003120:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003122:	00d5d79b          	srliw	a5,a1,0xd
    80003126:	0001c597          	auipc	a1,0x1c
    8000312a:	f2e5a583          	lw	a1,-210(a1) # 8001f054 <sb+0x1c>
    8000312e:	9dbd                	addw	a1,a1,a5
    80003130:	00000097          	auipc	ra,0x0
    80003134:	da4080e7          	jalr	-604(ra) # 80002ed4 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003138:	0074f713          	andi	a4,s1,7
    8000313c:	4785                	li	a5,1
    8000313e:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003142:	14ce                	slli	s1,s1,0x33
  if((bp->data[bi/8] & m) == 0)
    80003144:	90d9                	srli	s1,s1,0x36
    80003146:	00950733          	add	a4,a0,s1
    8000314a:	05874703          	lbu	a4,88(a4)
    8000314e:	00e7f6b3          	and	a3,a5,a4
    80003152:	c69d                	beqz	a3,80003180 <bfree+0x6c>
    80003154:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003156:	94aa                	add	s1,s1,a0
    80003158:	fff7c793          	not	a5,a5
    8000315c:	8f7d                	and	a4,a4,a5
    8000315e:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003162:	00001097          	auipc	ra,0x1
    80003166:	148080e7          	jalr	328(ra) # 800042aa <log_write>
  brelse(bp);
    8000316a:	854a                	mv	a0,s2
    8000316c:	00000097          	auipc	ra,0x0
    80003170:	e98080e7          	jalr	-360(ra) # 80003004 <brelse>
}
    80003174:	60e2                	ld	ra,24(sp)
    80003176:	6442                	ld	s0,16(sp)
    80003178:	64a2                	ld	s1,8(sp)
    8000317a:	6902                	ld	s2,0(sp)
    8000317c:	6105                	addi	sp,sp,32
    8000317e:	8082                	ret
    panic("freeing free block");
    80003180:	00005517          	auipc	a0,0x5
    80003184:	2a050513          	addi	a0,a0,672 # 80008420 <etext+0x420>
    80003188:	ffffd097          	auipc	ra,0xffffd
    8000318c:	3d8080e7          	jalr	984(ra) # 80000560 <panic>

0000000080003190 <balloc>:
{
    80003190:	715d                	addi	sp,sp,-80
    80003192:	e486                	sd	ra,72(sp)
    80003194:	e0a2                	sd	s0,64(sp)
    80003196:	fc26                	sd	s1,56(sp)
    80003198:	0880                	addi	s0,sp,80
  for(b = 0; b < sb.size; b += BPB){
    8000319a:	0001c797          	auipc	a5,0x1c
    8000319e:	ea27a783          	lw	a5,-350(a5) # 8001f03c <sb+0x4>
    800031a2:	10078863          	beqz	a5,800032b2 <balloc+0x122>
    800031a6:	f84a                	sd	s2,48(sp)
    800031a8:	f44e                	sd	s3,40(sp)
    800031aa:	f052                	sd	s4,32(sp)
    800031ac:	ec56                	sd	s5,24(sp)
    800031ae:	e85a                	sd	s6,16(sp)
    800031b0:	e45e                	sd	s7,8(sp)
    800031b2:	e062                	sd	s8,0(sp)
    800031b4:	8baa                	mv	s7,a0
    800031b6:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800031b8:	0001cb17          	auipc	s6,0x1c
    800031bc:	e80b0b13          	addi	s6,s6,-384 # 8001f038 <sb>
      m = 1 << (bi % 8);
    800031c0:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800031c2:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    800031c4:	6c09                	lui	s8,0x2
    800031c6:	a049                	j	80003248 <balloc+0xb8>
        bp->data[bi/8] |= m;  // Mark block in use.
    800031c8:	97ca                	add	a5,a5,s2
    800031ca:	8e55                	or	a2,a2,a3
    800031cc:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    800031d0:	854a                	mv	a0,s2
    800031d2:	00001097          	auipc	ra,0x1
    800031d6:	0d8080e7          	jalr	216(ra) # 800042aa <log_write>
        brelse(bp);
    800031da:	854a                	mv	a0,s2
    800031dc:	00000097          	auipc	ra,0x0
    800031e0:	e28080e7          	jalr	-472(ra) # 80003004 <brelse>
  bp = bread(dev, bno);
    800031e4:	85a6                	mv	a1,s1
    800031e6:	855e                	mv	a0,s7
    800031e8:	00000097          	auipc	ra,0x0
    800031ec:	cec080e7          	jalr	-788(ra) # 80002ed4 <bread>
    800031f0:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800031f2:	40000613          	li	a2,1024
    800031f6:	4581                	li	a1,0
    800031f8:	05850513          	addi	a0,a0,88
    800031fc:	ffffe097          	auipc	ra,0xffffe
    80003200:	b3a080e7          	jalr	-1222(ra) # 80000d36 <memset>
  log_write(bp);
    80003204:	854a                	mv	a0,s2
    80003206:	00001097          	auipc	ra,0x1
    8000320a:	0a4080e7          	jalr	164(ra) # 800042aa <log_write>
  brelse(bp);
    8000320e:	854a                	mv	a0,s2
    80003210:	00000097          	auipc	ra,0x0
    80003214:	df4080e7          	jalr	-524(ra) # 80003004 <brelse>
}
    80003218:	7942                	ld	s2,48(sp)
    8000321a:	79a2                	ld	s3,40(sp)
    8000321c:	7a02                	ld	s4,32(sp)
    8000321e:	6ae2                	ld	s5,24(sp)
    80003220:	6b42                	ld	s6,16(sp)
    80003222:	6ba2                	ld	s7,8(sp)
    80003224:	6c02                	ld	s8,0(sp)
}
    80003226:	8526                	mv	a0,s1
    80003228:	60a6                	ld	ra,72(sp)
    8000322a:	6406                	ld	s0,64(sp)
    8000322c:	74e2                	ld	s1,56(sp)
    8000322e:	6161                	addi	sp,sp,80
    80003230:	8082                	ret
    brelse(bp);
    80003232:	854a                	mv	a0,s2
    80003234:	00000097          	auipc	ra,0x0
    80003238:	dd0080e7          	jalr	-560(ra) # 80003004 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    8000323c:	015c0abb          	addw	s5,s8,s5
    80003240:	004b2783          	lw	a5,4(s6)
    80003244:	06faf063          	bgeu	s5,a5,800032a4 <balloc+0x114>
    bp = bread(dev, BBLOCK(b, sb));
    80003248:	41fad79b          	sraiw	a5,s5,0x1f
    8000324c:	0137d79b          	srliw	a5,a5,0x13
    80003250:	015787bb          	addw	a5,a5,s5
    80003254:	40d7d79b          	sraiw	a5,a5,0xd
    80003258:	01cb2583          	lw	a1,28(s6)
    8000325c:	9dbd                	addw	a1,a1,a5
    8000325e:	855e                	mv	a0,s7
    80003260:	00000097          	auipc	ra,0x0
    80003264:	c74080e7          	jalr	-908(ra) # 80002ed4 <bread>
    80003268:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000326a:	004b2503          	lw	a0,4(s6)
    8000326e:	84d6                	mv	s1,s5
    80003270:	4701                	li	a4,0
    80003272:	fca4f0e3          	bgeu	s1,a0,80003232 <balloc+0xa2>
      m = 1 << (bi % 8);
    80003276:	00777693          	andi	a3,a4,7
    8000327a:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    8000327e:	41f7579b          	sraiw	a5,a4,0x1f
    80003282:	01d7d79b          	srliw	a5,a5,0x1d
    80003286:	9fb9                	addw	a5,a5,a4
    80003288:	4037d79b          	sraiw	a5,a5,0x3
    8000328c:	00f90633          	add	a2,s2,a5
    80003290:	05864603          	lbu	a2,88(a2)
    80003294:	00c6f5b3          	and	a1,a3,a2
    80003298:	d985                	beqz	a1,800031c8 <balloc+0x38>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000329a:	2705                	addiw	a4,a4,1
    8000329c:	2485                	addiw	s1,s1,1
    8000329e:	fd471ae3          	bne	a4,s4,80003272 <balloc+0xe2>
    800032a2:	bf41                	j	80003232 <balloc+0xa2>
    800032a4:	7942                	ld	s2,48(sp)
    800032a6:	79a2                	ld	s3,40(sp)
    800032a8:	7a02                	ld	s4,32(sp)
    800032aa:	6ae2                	ld	s5,24(sp)
    800032ac:	6b42                	ld	s6,16(sp)
    800032ae:	6ba2                	ld	s7,8(sp)
    800032b0:	6c02                	ld	s8,0(sp)
  printf("balloc: out of blocks\n");
    800032b2:	00005517          	auipc	a0,0x5
    800032b6:	18650513          	addi	a0,a0,390 # 80008438 <etext+0x438>
    800032ba:	ffffd097          	auipc	ra,0xffffd
    800032be:	2f0080e7          	jalr	752(ra) # 800005aa <printf>
  return 0;
    800032c2:	4481                	li	s1,0
    800032c4:	b78d                	j	80003226 <balloc+0x96>

00000000800032c6 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800032c6:	7179                	addi	sp,sp,-48
    800032c8:	f406                	sd	ra,40(sp)
    800032ca:	f022                	sd	s0,32(sp)
    800032cc:	ec26                	sd	s1,24(sp)
    800032ce:	e84a                	sd	s2,16(sp)
    800032d0:	e44e                	sd	s3,8(sp)
    800032d2:	1800                	addi	s0,sp,48
    800032d4:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    800032d6:	47ad                	li	a5,11
    800032d8:	02b7e563          	bltu	a5,a1,80003302 <bmap+0x3c>
    if((addr = ip->addrs[bn]) == 0){
    800032dc:	02059793          	slli	a5,a1,0x20
    800032e0:	01e7d593          	srli	a1,a5,0x1e
    800032e4:	00b504b3          	add	s1,a0,a1
    800032e8:	0504a903          	lw	s2,80(s1)
    800032ec:	06091b63          	bnez	s2,80003362 <bmap+0x9c>
      addr = balloc(ip->dev);
    800032f0:	4108                	lw	a0,0(a0)
    800032f2:	00000097          	auipc	ra,0x0
    800032f6:	e9e080e7          	jalr	-354(ra) # 80003190 <balloc>
    800032fa:	892a                	mv	s2,a0
      if(addr == 0)
    800032fc:	c13d                	beqz	a0,80003362 <bmap+0x9c>
        return 0;
      ip->addrs[bn] = addr;
    800032fe:	c8a8                	sw	a0,80(s1)
    80003300:	a08d                	j	80003362 <bmap+0x9c>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003302:	ff45849b          	addiw	s1,a1,-12

  if(bn < NINDIRECT){
    80003306:	0ff00793          	li	a5,255
    8000330a:	0897e363          	bltu	a5,s1,80003390 <bmap+0xca>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    8000330e:	08052903          	lw	s2,128(a0)
    80003312:	00091d63          	bnez	s2,8000332c <bmap+0x66>
      addr = balloc(ip->dev);
    80003316:	4108                	lw	a0,0(a0)
    80003318:	00000097          	auipc	ra,0x0
    8000331c:	e78080e7          	jalr	-392(ra) # 80003190 <balloc>
    80003320:	892a                	mv	s2,a0
      if(addr == 0)
    80003322:	c121                	beqz	a0,80003362 <bmap+0x9c>
    80003324:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003326:	08a9a023          	sw	a0,128(s3)
    8000332a:	a011                	j	8000332e <bmap+0x68>
    8000332c:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000332e:	85ca                	mv	a1,s2
    80003330:	0009a503          	lw	a0,0(s3)
    80003334:	00000097          	auipc	ra,0x0
    80003338:	ba0080e7          	jalr	-1120(ra) # 80002ed4 <bread>
    8000333c:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    8000333e:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003342:	02049713          	slli	a4,s1,0x20
    80003346:	01e75593          	srli	a1,a4,0x1e
    8000334a:	00b784b3          	add	s1,a5,a1
    8000334e:	0004a903          	lw	s2,0(s1)
    80003352:	02090063          	beqz	s2,80003372 <bmap+0xac>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003356:	8552                	mv	a0,s4
    80003358:	00000097          	auipc	ra,0x0
    8000335c:	cac080e7          	jalr	-852(ra) # 80003004 <brelse>
    return addr;
    80003360:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003362:	854a                	mv	a0,s2
    80003364:	70a2                	ld	ra,40(sp)
    80003366:	7402                	ld	s0,32(sp)
    80003368:	64e2                	ld	s1,24(sp)
    8000336a:	6942                	ld	s2,16(sp)
    8000336c:	69a2                	ld	s3,8(sp)
    8000336e:	6145                	addi	sp,sp,48
    80003370:	8082                	ret
      addr = balloc(ip->dev);
    80003372:	0009a503          	lw	a0,0(s3)
    80003376:	00000097          	auipc	ra,0x0
    8000337a:	e1a080e7          	jalr	-486(ra) # 80003190 <balloc>
    8000337e:	892a                	mv	s2,a0
      if(addr){
    80003380:	d979                	beqz	a0,80003356 <bmap+0x90>
        a[bn] = addr;
    80003382:	c088                	sw	a0,0(s1)
        log_write(bp);
    80003384:	8552                	mv	a0,s4
    80003386:	00001097          	auipc	ra,0x1
    8000338a:	f24080e7          	jalr	-220(ra) # 800042aa <log_write>
    8000338e:	b7e1                	j	80003356 <bmap+0x90>
    80003390:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003392:	00005517          	auipc	a0,0x5
    80003396:	0be50513          	addi	a0,a0,190 # 80008450 <etext+0x450>
    8000339a:	ffffd097          	auipc	ra,0xffffd
    8000339e:	1c6080e7          	jalr	454(ra) # 80000560 <panic>

00000000800033a2 <iget>:
{
    800033a2:	7179                	addi	sp,sp,-48
    800033a4:	f406                	sd	ra,40(sp)
    800033a6:	f022                	sd	s0,32(sp)
    800033a8:	ec26                	sd	s1,24(sp)
    800033aa:	e84a                	sd	s2,16(sp)
    800033ac:	e44e                	sd	s3,8(sp)
    800033ae:	e052                	sd	s4,0(sp)
    800033b0:	1800                	addi	s0,sp,48
    800033b2:	89aa                	mv	s3,a0
    800033b4:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800033b6:	0001c517          	auipc	a0,0x1c
    800033ba:	ca250513          	addi	a0,a0,-862 # 8001f058 <itable>
    800033be:	ffffe097          	auipc	ra,0xffffe
    800033c2:	880080e7          	jalr	-1920(ra) # 80000c3e <acquire>
  empty = 0;
    800033c6:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800033c8:	0001c497          	auipc	s1,0x1c
    800033cc:	ca848493          	addi	s1,s1,-856 # 8001f070 <itable+0x18>
    800033d0:	0001d697          	auipc	a3,0x1d
    800033d4:	73068693          	addi	a3,a3,1840 # 80020b00 <log>
    800033d8:	a039                	j	800033e6 <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800033da:	02090b63          	beqz	s2,80003410 <iget+0x6e>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800033de:	08848493          	addi	s1,s1,136
    800033e2:	02d48a63          	beq	s1,a3,80003416 <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800033e6:	449c                	lw	a5,8(s1)
    800033e8:	fef059e3          	blez	a5,800033da <iget+0x38>
    800033ec:	4098                	lw	a4,0(s1)
    800033ee:	ff3716e3          	bne	a4,s3,800033da <iget+0x38>
    800033f2:	40d8                	lw	a4,4(s1)
    800033f4:	ff4713e3          	bne	a4,s4,800033da <iget+0x38>
      ip->ref++;
    800033f8:	2785                	addiw	a5,a5,1
    800033fa:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800033fc:	0001c517          	auipc	a0,0x1c
    80003400:	c5c50513          	addi	a0,a0,-932 # 8001f058 <itable>
    80003404:	ffffe097          	auipc	ra,0xffffe
    80003408:	8ea080e7          	jalr	-1814(ra) # 80000cee <release>
      return ip;
    8000340c:	8926                	mv	s2,s1
    8000340e:	a03d                	j	8000343c <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003410:	f7f9                	bnez	a5,800033de <iget+0x3c>
      empty = ip;
    80003412:	8926                	mv	s2,s1
    80003414:	b7e9                	j	800033de <iget+0x3c>
  if(empty == 0)
    80003416:	02090c63          	beqz	s2,8000344e <iget+0xac>
  ip->dev = dev;
    8000341a:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    8000341e:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80003422:	4785                	li	a5,1
    80003424:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80003428:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    8000342c:	0001c517          	auipc	a0,0x1c
    80003430:	c2c50513          	addi	a0,a0,-980 # 8001f058 <itable>
    80003434:	ffffe097          	auipc	ra,0xffffe
    80003438:	8ba080e7          	jalr	-1862(ra) # 80000cee <release>
}
    8000343c:	854a                	mv	a0,s2
    8000343e:	70a2                	ld	ra,40(sp)
    80003440:	7402                	ld	s0,32(sp)
    80003442:	64e2                	ld	s1,24(sp)
    80003444:	6942                	ld	s2,16(sp)
    80003446:	69a2                	ld	s3,8(sp)
    80003448:	6a02                	ld	s4,0(sp)
    8000344a:	6145                	addi	sp,sp,48
    8000344c:	8082                	ret
    panic("iget: no inodes");
    8000344e:	00005517          	auipc	a0,0x5
    80003452:	01a50513          	addi	a0,a0,26 # 80008468 <etext+0x468>
    80003456:	ffffd097          	auipc	ra,0xffffd
    8000345a:	10a080e7          	jalr	266(ra) # 80000560 <panic>

000000008000345e <fsinit>:
fsinit(int dev) {
    8000345e:	7179                	addi	sp,sp,-48
    80003460:	f406                	sd	ra,40(sp)
    80003462:	f022                	sd	s0,32(sp)
    80003464:	ec26                	sd	s1,24(sp)
    80003466:	e84a                	sd	s2,16(sp)
    80003468:	e44e                	sd	s3,8(sp)
    8000346a:	1800                	addi	s0,sp,48
    8000346c:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    8000346e:	4585                	li	a1,1
    80003470:	00000097          	auipc	ra,0x0
    80003474:	a64080e7          	jalr	-1436(ra) # 80002ed4 <bread>
    80003478:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000347a:	0001c997          	auipc	s3,0x1c
    8000347e:	bbe98993          	addi	s3,s3,-1090 # 8001f038 <sb>
    80003482:	02000613          	li	a2,32
    80003486:	05850593          	addi	a1,a0,88
    8000348a:	854e                	mv	a0,s3
    8000348c:	ffffe097          	auipc	ra,0xffffe
    80003490:	90e080e7          	jalr	-1778(ra) # 80000d9a <memmove>
  brelse(bp);
    80003494:	8526                	mv	a0,s1
    80003496:	00000097          	auipc	ra,0x0
    8000349a:	b6e080e7          	jalr	-1170(ra) # 80003004 <brelse>
  if(sb.magic != FSMAGIC)
    8000349e:	0009a703          	lw	a4,0(s3)
    800034a2:	102037b7          	lui	a5,0x10203
    800034a6:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800034aa:	02f71263          	bne	a4,a5,800034ce <fsinit+0x70>
  initlog(dev, &sb);
    800034ae:	0001c597          	auipc	a1,0x1c
    800034b2:	b8a58593          	addi	a1,a1,-1142 # 8001f038 <sb>
    800034b6:	854a                	mv	a0,s2
    800034b8:	00001097          	auipc	ra,0x1
    800034bc:	b7c080e7          	jalr	-1156(ra) # 80004034 <initlog>
}
    800034c0:	70a2                	ld	ra,40(sp)
    800034c2:	7402                	ld	s0,32(sp)
    800034c4:	64e2                	ld	s1,24(sp)
    800034c6:	6942                	ld	s2,16(sp)
    800034c8:	69a2                	ld	s3,8(sp)
    800034ca:	6145                	addi	sp,sp,48
    800034cc:	8082                	ret
    panic("invalid file system");
    800034ce:	00005517          	auipc	a0,0x5
    800034d2:	faa50513          	addi	a0,a0,-86 # 80008478 <etext+0x478>
    800034d6:	ffffd097          	auipc	ra,0xffffd
    800034da:	08a080e7          	jalr	138(ra) # 80000560 <panic>

00000000800034de <iinit>:
{
    800034de:	7179                	addi	sp,sp,-48
    800034e0:	f406                	sd	ra,40(sp)
    800034e2:	f022                	sd	s0,32(sp)
    800034e4:	ec26                	sd	s1,24(sp)
    800034e6:	e84a                	sd	s2,16(sp)
    800034e8:	e44e                	sd	s3,8(sp)
    800034ea:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800034ec:	00005597          	auipc	a1,0x5
    800034f0:	fa458593          	addi	a1,a1,-92 # 80008490 <etext+0x490>
    800034f4:	0001c517          	auipc	a0,0x1c
    800034f8:	b6450513          	addi	a0,a0,-1180 # 8001f058 <itable>
    800034fc:	ffffd097          	auipc	ra,0xffffd
    80003500:	6ae080e7          	jalr	1710(ra) # 80000baa <initlock>
  for(i = 0; i < NINODE; i++) {
    80003504:	0001c497          	auipc	s1,0x1c
    80003508:	b7c48493          	addi	s1,s1,-1156 # 8001f080 <itable+0x28>
    8000350c:	0001d997          	auipc	s3,0x1d
    80003510:	60498993          	addi	s3,s3,1540 # 80020b10 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003514:	00005917          	auipc	s2,0x5
    80003518:	f8490913          	addi	s2,s2,-124 # 80008498 <etext+0x498>
    8000351c:	85ca                	mv	a1,s2
    8000351e:	8526                	mv	a0,s1
    80003520:	00001097          	auipc	ra,0x1
    80003524:	e6e080e7          	jalr	-402(ra) # 8000438e <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003528:	08848493          	addi	s1,s1,136
    8000352c:	ff3498e3          	bne	s1,s3,8000351c <iinit+0x3e>
}
    80003530:	70a2                	ld	ra,40(sp)
    80003532:	7402                	ld	s0,32(sp)
    80003534:	64e2                	ld	s1,24(sp)
    80003536:	6942                	ld	s2,16(sp)
    80003538:	69a2                	ld	s3,8(sp)
    8000353a:	6145                	addi	sp,sp,48
    8000353c:	8082                	ret

000000008000353e <ialloc>:
{
    8000353e:	7139                	addi	sp,sp,-64
    80003540:	fc06                	sd	ra,56(sp)
    80003542:	f822                	sd	s0,48(sp)
    80003544:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    80003546:	0001c717          	auipc	a4,0x1c
    8000354a:	afe72703          	lw	a4,-1282(a4) # 8001f044 <sb+0xc>
    8000354e:	4785                	li	a5,1
    80003550:	06e7f463          	bgeu	a5,a4,800035b8 <ialloc+0x7a>
    80003554:	f426                	sd	s1,40(sp)
    80003556:	f04a                	sd	s2,32(sp)
    80003558:	ec4e                	sd	s3,24(sp)
    8000355a:	e852                	sd	s4,16(sp)
    8000355c:	e456                	sd	s5,8(sp)
    8000355e:	e05a                	sd	s6,0(sp)
    80003560:	8aaa                	mv	s5,a0
    80003562:	8b2e                	mv	s6,a1
    80003564:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    80003566:	0001ca17          	auipc	s4,0x1c
    8000356a:	ad2a0a13          	addi	s4,s4,-1326 # 8001f038 <sb>
    8000356e:	00495593          	srli	a1,s2,0x4
    80003572:	018a2783          	lw	a5,24(s4)
    80003576:	9dbd                	addw	a1,a1,a5
    80003578:	8556                	mv	a0,s5
    8000357a:	00000097          	auipc	ra,0x0
    8000357e:	95a080e7          	jalr	-1702(ra) # 80002ed4 <bread>
    80003582:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003584:	05850993          	addi	s3,a0,88
    80003588:	00f97793          	andi	a5,s2,15
    8000358c:	079a                	slli	a5,a5,0x6
    8000358e:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003590:	00099783          	lh	a5,0(s3)
    80003594:	cf9d                	beqz	a5,800035d2 <ialloc+0x94>
    brelse(bp);
    80003596:	00000097          	auipc	ra,0x0
    8000359a:	a6e080e7          	jalr	-1426(ra) # 80003004 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    8000359e:	0905                	addi	s2,s2,1
    800035a0:	00ca2703          	lw	a4,12(s4)
    800035a4:	0009079b          	sext.w	a5,s2
    800035a8:	fce7e3e3          	bltu	a5,a4,8000356e <ialloc+0x30>
    800035ac:	74a2                	ld	s1,40(sp)
    800035ae:	7902                	ld	s2,32(sp)
    800035b0:	69e2                	ld	s3,24(sp)
    800035b2:	6a42                	ld	s4,16(sp)
    800035b4:	6aa2                	ld	s5,8(sp)
    800035b6:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    800035b8:	00005517          	auipc	a0,0x5
    800035bc:	ee850513          	addi	a0,a0,-280 # 800084a0 <etext+0x4a0>
    800035c0:	ffffd097          	auipc	ra,0xffffd
    800035c4:	fea080e7          	jalr	-22(ra) # 800005aa <printf>
  return 0;
    800035c8:	4501                	li	a0,0
}
    800035ca:	70e2                	ld	ra,56(sp)
    800035cc:	7442                	ld	s0,48(sp)
    800035ce:	6121                	addi	sp,sp,64
    800035d0:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800035d2:	04000613          	li	a2,64
    800035d6:	4581                	li	a1,0
    800035d8:	854e                	mv	a0,s3
    800035da:	ffffd097          	auipc	ra,0xffffd
    800035de:	75c080e7          	jalr	1884(ra) # 80000d36 <memset>
      dip->type = type;
    800035e2:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800035e6:	8526                	mv	a0,s1
    800035e8:	00001097          	auipc	ra,0x1
    800035ec:	cc2080e7          	jalr	-830(ra) # 800042aa <log_write>
      brelse(bp);
    800035f0:	8526                	mv	a0,s1
    800035f2:	00000097          	auipc	ra,0x0
    800035f6:	a12080e7          	jalr	-1518(ra) # 80003004 <brelse>
      return iget(dev, inum);
    800035fa:	0009059b          	sext.w	a1,s2
    800035fe:	8556                	mv	a0,s5
    80003600:	00000097          	auipc	ra,0x0
    80003604:	da2080e7          	jalr	-606(ra) # 800033a2 <iget>
    80003608:	74a2                	ld	s1,40(sp)
    8000360a:	7902                	ld	s2,32(sp)
    8000360c:	69e2                	ld	s3,24(sp)
    8000360e:	6a42                	ld	s4,16(sp)
    80003610:	6aa2                	ld	s5,8(sp)
    80003612:	6b02                	ld	s6,0(sp)
    80003614:	bf5d                	j	800035ca <ialloc+0x8c>

0000000080003616 <iupdate>:
{
    80003616:	1101                	addi	sp,sp,-32
    80003618:	ec06                	sd	ra,24(sp)
    8000361a:	e822                	sd	s0,16(sp)
    8000361c:	e426                	sd	s1,8(sp)
    8000361e:	e04a                	sd	s2,0(sp)
    80003620:	1000                	addi	s0,sp,32
    80003622:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003624:	415c                	lw	a5,4(a0)
    80003626:	0047d79b          	srliw	a5,a5,0x4
    8000362a:	0001c597          	auipc	a1,0x1c
    8000362e:	a265a583          	lw	a1,-1498(a1) # 8001f050 <sb+0x18>
    80003632:	9dbd                	addw	a1,a1,a5
    80003634:	4108                	lw	a0,0(a0)
    80003636:	00000097          	auipc	ra,0x0
    8000363a:	89e080e7          	jalr	-1890(ra) # 80002ed4 <bread>
    8000363e:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003640:	05850793          	addi	a5,a0,88
    80003644:	40d8                	lw	a4,4(s1)
    80003646:	8b3d                	andi	a4,a4,15
    80003648:	071a                	slli	a4,a4,0x6
    8000364a:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000364c:	04449703          	lh	a4,68(s1)
    80003650:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003654:	04649703          	lh	a4,70(s1)
    80003658:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000365c:	04849703          	lh	a4,72(s1)
    80003660:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003664:	04a49703          	lh	a4,74(s1)
    80003668:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000366c:	44f8                	lw	a4,76(s1)
    8000366e:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003670:	03400613          	li	a2,52
    80003674:	05048593          	addi	a1,s1,80
    80003678:	00c78513          	addi	a0,a5,12
    8000367c:	ffffd097          	auipc	ra,0xffffd
    80003680:	71e080e7          	jalr	1822(ra) # 80000d9a <memmove>
  log_write(bp);
    80003684:	854a                	mv	a0,s2
    80003686:	00001097          	auipc	ra,0x1
    8000368a:	c24080e7          	jalr	-988(ra) # 800042aa <log_write>
  brelse(bp);
    8000368e:	854a                	mv	a0,s2
    80003690:	00000097          	auipc	ra,0x0
    80003694:	974080e7          	jalr	-1676(ra) # 80003004 <brelse>
}
    80003698:	60e2                	ld	ra,24(sp)
    8000369a:	6442                	ld	s0,16(sp)
    8000369c:	64a2                	ld	s1,8(sp)
    8000369e:	6902                	ld	s2,0(sp)
    800036a0:	6105                	addi	sp,sp,32
    800036a2:	8082                	ret

00000000800036a4 <idup>:
{
    800036a4:	1101                	addi	sp,sp,-32
    800036a6:	ec06                	sd	ra,24(sp)
    800036a8:	e822                	sd	s0,16(sp)
    800036aa:	e426                	sd	s1,8(sp)
    800036ac:	1000                	addi	s0,sp,32
    800036ae:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800036b0:	0001c517          	auipc	a0,0x1c
    800036b4:	9a850513          	addi	a0,a0,-1624 # 8001f058 <itable>
    800036b8:	ffffd097          	auipc	ra,0xffffd
    800036bc:	586080e7          	jalr	1414(ra) # 80000c3e <acquire>
  ip->ref++;
    800036c0:	449c                	lw	a5,8(s1)
    800036c2:	2785                	addiw	a5,a5,1
    800036c4:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800036c6:	0001c517          	auipc	a0,0x1c
    800036ca:	99250513          	addi	a0,a0,-1646 # 8001f058 <itable>
    800036ce:	ffffd097          	auipc	ra,0xffffd
    800036d2:	620080e7          	jalr	1568(ra) # 80000cee <release>
}
    800036d6:	8526                	mv	a0,s1
    800036d8:	60e2                	ld	ra,24(sp)
    800036da:	6442                	ld	s0,16(sp)
    800036dc:	64a2                	ld	s1,8(sp)
    800036de:	6105                	addi	sp,sp,32
    800036e0:	8082                	ret

00000000800036e2 <ilock>:
{
    800036e2:	1101                	addi	sp,sp,-32
    800036e4:	ec06                	sd	ra,24(sp)
    800036e6:	e822                	sd	s0,16(sp)
    800036e8:	e426                	sd	s1,8(sp)
    800036ea:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800036ec:	c10d                	beqz	a0,8000370e <ilock+0x2c>
    800036ee:	84aa                	mv	s1,a0
    800036f0:	451c                	lw	a5,8(a0)
    800036f2:	00f05e63          	blez	a5,8000370e <ilock+0x2c>
  acquiresleep(&ip->lock);
    800036f6:	0541                	addi	a0,a0,16
    800036f8:	00001097          	auipc	ra,0x1
    800036fc:	cd0080e7          	jalr	-816(ra) # 800043c8 <acquiresleep>
  if(ip->valid == 0){
    80003700:	40bc                	lw	a5,64(s1)
    80003702:	cf99                	beqz	a5,80003720 <ilock+0x3e>
}
    80003704:	60e2                	ld	ra,24(sp)
    80003706:	6442                	ld	s0,16(sp)
    80003708:	64a2                	ld	s1,8(sp)
    8000370a:	6105                	addi	sp,sp,32
    8000370c:	8082                	ret
    8000370e:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003710:	00005517          	auipc	a0,0x5
    80003714:	da850513          	addi	a0,a0,-600 # 800084b8 <etext+0x4b8>
    80003718:	ffffd097          	auipc	ra,0xffffd
    8000371c:	e48080e7          	jalr	-440(ra) # 80000560 <panic>
    80003720:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003722:	40dc                	lw	a5,4(s1)
    80003724:	0047d79b          	srliw	a5,a5,0x4
    80003728:	0001c597          	auipc	a1,0x1c
    8000372c:	9285a583          	lw	a1,-1752(a1) # 8001f050 <sb+0x18>
    80003730:	9dbd                	addw	a1,a1,a5
    80003732:	4088                	lw	a0,0(s1)
    80003734:	fffff097          	auipc	ra,0xfffff
    80003738:	7a0080e7          	jalr	1952(ra) # 80002ed4 <bread>
    8000373c:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000373e:	05850593          	addi	a1,a0,88
    80003742:	40dc                	lw	a5,4(s1)
    80003744:	8bbd                	andi	a5,a5,15
    80003746:	079a                	slli	a5,a5,0x6
    80003748:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000374a:	00059783          	lh	a5,0(a1)
    8000374e:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003752:	00259783          	lh	a5,2(a1)
    80003756:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000375a:	00459783          	lh	a5,4(a1)
    8000375e:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003762:	00659783          	lh	a5,6(a1)
    80003766:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000376a:	459c                	lw	a5,8(a1)
    8000376c:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000376e:	03400613          	li	a2,52
    80003772:	05b1                	addi	a1,a1,12
    80003774:	05048513          	addi	a0,s1,80
    80003778:	ffffd097          	auipc	ra,0xffffd
    8000377c:	622080e7          	jalr	1570(ra) # 80000d9a <memmove>
    brelse(bp);
    80003780:	854a                	mv	a0,s2
    80003782:	00000097          	auipc	ra,0x0
    80003786:	882080e7          	jalr	-1918(ra) # 80003004 <brelse>
    ip->valid = 1;
    8000378a:	4785                	li	a5,1
    8000378c:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    8000378e:	04449783          	lh	a5,68(s1)
    80003792:	c399                	beqz	a5,80003798 <ilock+0xb6>
    80003794:	6902                	ld	s2,0(sp)
    80003796:	b7bd                	j	80003704 <ilock+0x22>
      panic("ilock: no type");
    80003798:	00005517          	auipc	a0,0x5
    8000379c:	d2850513          	addi	a0,a0,-728 # 800084c0 <etext+0x4c0>
    800037a0:	ffffd097          	auipc	ra,0xffffd
    800037a4:	dc0080e7          	jalr	-576(ra) # 80000560 <panic>

00000000800037a8 <iunlock>:
{
    800037a8:	1101                	addi	sp,sp,-32
    800037aa:	ec06                	sd	ra,24(sp)
    800037ac:	e822                	sd	s0,16(sp)
    800037ae:	e426                	sd	s1,8(sp)
    800037b0:	e04a                	sd	s2,0(sp)
    800037b2:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800037b4:	c905                	beqz	a0,800037e4 <iunlock+0x3c>
    800037b6:	84aa                	mv	s1,a0
    800037b8:	01050913          	addi	s2,a0,16
    800037bc:	854a                	mv	a0,s2
    800037be:	00001097          	auipc	ra,0x1
    800037c2:	ca4080e7          	jalr	-860(ra) # 80004462 <holdingsleep>
    800037c6:	cd19                	beqz	a0,800037e4 <iunlock+0x3c>
    800037c8:	449c                	lw	a5,8(s1)
    800037ca:	00f05d63          	blez	a5,800037e4 <iunlock+0x3c>
  releasesleep(&ip->lock);
    800037ce:	854a                	mv	a0,s2
    800037d0:	00001097          	auipc	ra,0x1
    800037d4:	c4e080e7          	jalr	-946(ra) # 8000441e <releasesleep>
}
    800037d8:	60e2                	ld	ra,24(sp)
    800037da:	6442                	ld	s0,16(sp)
    800037dc:	64a2                	ld	s1,8(sp)
    800037de:	6902                	ld	s2,0(sp)
    800037e0:	6105                	addi	sp,sp,32
    800037e2:	8082                	ret
    panic("iunlock");
    800037e4:	00005517          	auipc	a0,0x5
    800037e8:	cec50513          	addi	a0,a0,-788 # 800084d0 <etext+0x4d0>
    800037ec:	ffffd097          	auipc	ra,0xffffd
    800037f0:	d74080e7          	jalr	-652(ra) # 80000560 <panic>

00000000800037f4 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800037f4:	7179                	addi	sp,sp,-48
    800037f6:	f406                	sd	ra,40(sp)
    800037f8:	f022                	sd	s0,32(sp)
    800037fa:	ec26                	sd	s1,24(sp)
    800037fc:	e84a                	sd	s2,16(sp)
    800037fe:	e44e                	sd	s3,8(sp)
    80003800:	1800                	addi	s0,sp,48
    80003802:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003804:	05050493          	addi	s1,a0,80
    80003808:	08050913          	addi	s2,a0,128
    8000380c:	a021                	j	80003814 <itrunc+0x20>
    8000380e:	0491                	addi	s1,s1,4
    80003810:	01248d63          	beq	s1,s2,8000382a <itrunc+0x36>
    if(ip->addrs[i]){
    80003814:	408c                	lw	a1,0(s1)
    80003816:	dde5                	beqz	a1,8000380e <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003818:	0009a503          	lw	a0,0(s3)
    8000381c:	00000097          	auipc	ra,0x0
    80003820:	8f8080e7          	jalr	-1800(ra) # 80003114 <bfree>
      ip->addrs[i] = 0;
    80003824:	0004a023          	sw	zero,0(s1)
    80003828:	b7dd                	j	8000380e <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    8000382a:	0809a583          	lw	a1,128(s3)
    8000382e:	ed99                	bnez	a1,8000384c <itrunc+0x58>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003830:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003834:	854e                	mv	a0,s3
    80003836:	00000097          	auipc	ra,0x0
    8000383a:	de0080e7          	jalr	-544(ra) # 80003616 <iupdate>
}
    8000383e:	70a2                	ld	ra,40(sp)
    80003840:	7402                	ld	s0,32(sp)
    80003842:	64e2                	ld	s1,24(sp)
    80003844:	6942                	ld	s2,16(sp)
    80003846:	69a2                	ld	s3,8(sp)
    80003848:	6145                	addi	sp,sp,48
    8000384a:	8082                	ret
    8000384c:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000384e:	0009a503          	lw	a0,0(s3)
    80003852:	fffff097          	auipc	ra,0xfffff
    80003856:	682080e7          	jalr	1666(ra) # 80002ed4 <bread>
    8000385a:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    8000385c:	05850493          	addi	s1,a0,88
    80003860:	45850913          	addi	s2,a0,1112
    80003864:	a021                	j	8000386c <itrunc+0x78>
    80003866:	0491                	addi	s1,s1,4
    80003868:	01248b63          	beq	s1,s2,8000387e <itrunc+0x8a>
      if(a[j])
    8000386c:	408c                	lw	a1,0(s1)
    8000386e:	dde5                	beqz	a1,80003866 <itrunc+0x72>
        bfree(ip->dev, a[j]);
    80003870:	0009a503          	lw	a0,0(s3)
    80003874:	00000097          	auipc	ra,0x0
    80003878:	8a0080e7          	jalr	-1888(ra) # 80003114 <bfree>
    8000387c:	b7ed                	j	80003866 <itrunc+0x72>
    brelse(bp);
    8000387e:	8552                	mv	a0,s4
    80003880:	fffff097          	auipc	ra,0xfffff
    80003884:	784080e7          	jalr	1924(ra) # 80003004 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003888:	0809a583          	lw	a1,128(s3)
    8000388c:	0009a503          	lw	a0,0(s3)
    80003890:	00000097          	auipc	ra,0x0
    80003894:	884080e7          	jalr	-1916(ra) # 80003114 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003898:	0809a023          	sw	zero,128(s3)
    8000389c:	6a02                	ld	s4,0(sp)
    8000389e:	bf49                	j	80003830 <itrunc+0x3c>

00000000800038a0 <iput>:
{
    800038a0:	1101                	addi	sp,sp,-32
    800038a2:	ec06                	sd	ra,24(sp)
    800038a4:	e822                	sd	s0,16(sp)
    800038a6:	e426                	sd	s1,8(sp)
    800038a8:	1000                	addi	s0,sp,32
    800038aa:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800038ac:	0001b517          	auipc	a0,0x1b
    800038b0:	7ac50513          	addi	a0,a0,1964 # 8001f058 <itable>
    800038b4:	ffffd097          	auipc	ra,0xffffd
    800038b8:	38a080e7          	jalr	906(ra) # 80000c3e <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800038bc:	4498                	lw	a4,8(s1)
    800038be:	4785                	li	a5,1
    800038c0:	02f70263          	beq	a4,a5,800038e4 <iput+0x44>
  ip->ref--;
    800038c4:	449c                	lw	a5,8(s1)
    800038c6:	37fd                	addiw	a5,a5,-1
    800038c8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800038ca:	0001b517          	auipc	a0,0x1b
    800038ce:	78e50513          	addi	a0,a0,1934 # 8001f058 <itable>
    800038d2:	ffffd097          	auipc	ra,0xffffd
    800038d6:	41c080e7          	jalr	1052(ra) # 80000cee <release>
}
    800038da:	60e2                	ld	ra,24(sp)
    800038dc:	6442                	ld	s0,16(sp)
    800038de:	64a2                	ld	s1,8(sp)
    800038e0:	6105                	addi	sp,sp,32
    800038e2:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800038e4:	40bc                	lw	a5,64(s1)
    800038e6:	dff9                	beqz	a5,800038c4 <iput+0x24>
    800038e8:	04a49783          	lh	a5,74(s1)
    800038ec:	ffe1                	bnez	a5,800038c4 <iput+0x24>
    800038ee:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800038f0:	01048913          	addi	s2,s1,16
    800038f4:	854a                	mv	a0,s2
    800038f6:	00001097          	auipc	ra,0x1
    800038fa:	ad2080e7          	jalr	-1326(ra) # 800043c8 <acquiresleep>
    release(&itable.lock);
    800038fe:	0001b517          	auipc	a0,0x1b
    80003902:	75a50513          	addi	a0,a0,1882 # 8001f058 <itable>
    80003906:	ffffd097          	auipc	ra,0xffffd
    8000390a:	3e8080e7          	jalr	1000(ra) # 80000cee <release>
    itrunc(ip);
    8000390e:	8526                	mv	a0,s1
    80003910:	00000097          	auipc	ra,0x0
    80003914:	ee4080e7          	jalr	-284(ra) # 800037f4 <itrunc>
    ip->type = 0;
    80003918:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    8000391c:	8526                	mv	a0,s1
    8000391e:	00000097          	auipc	ra,0x0
    80003922:	cf8080e7          	jalr	-776(ra) # 80003616 <iupdate>
    ip->valid = 0;
    80003926:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    8000392a:	854a                	mv	a0,s2
    8000392c:	00001097          	auipc	ra,0x1
    80003930:	af2080e7          	jalr	-1294(ra) # 8000441e <releasesleep>
    acquire(&itable.lock);
    80003934:	0001b517          	auipc	a0,0x1b
    80003938:	72450513          	addi	a0,a0,1828 # 8001f058 <itable>
    8000393c:	ffffd097          	auipc	ra,0xffffd
    80003940:	302080e7          	jalr	770(ra) # 80000c3e <acquire>
    80003944:	6902                	ld	s2,0(sp)
    80003946:	bfbd                	j	800038c4 <iput+0x24>

0000000080003948 <iunlockput>:
{
    80003948:	1101                	addi	sp,sp,-32
    8000394a:	ec06                	sd	ra,24(sp)
    8000394c:	e822                	sd	s0,16(sp)
    8000394e:	e426                	sd	s1,8(sp)
    80003950:	1000                	addi	s0,sp,32
    80003952:	84aa                	mv	s1,a0
  iunlock(ip);
    80003954:	00000097          	auipc	ra,0x0
    80003958:	e54080e7          	jalr	-428(ra) # 800037a8 <iunlock>
  iput(ip);
    8000395c:	8526                	mv	a0,s1
    8000395e:	00000097          	auipc	ra,0x0
    80003962:	f42080e7          	jalr	-190(ra) # 800038a0 <iput>
}
    80003966:	60e2                	ld	ra,24(sp)
    80003968:	6442                	ld	s0,16(sp)
    8000396a:	64a2                	ld	s1,8(sp)
    8000396c:	6105                	addi	sp,sp,32
    8000396e:	8082                	ret

0000000080003970 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003970:	1141                	addi	sp,sp,-16
    80003972:	e406                	sd	ra,8(sp)
    80003974:	e022                	sd	s0,0(sp)
    80003976:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003978:	411c                	lw	a5,0(a0)
    8000397a:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    8000397c:	415c                	lw	a5,4(a0)
    8000397e:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003980:	04451783          	lh	a5,68(a0)
    80003984:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003988:	04a51783          	lh	a5,74(a0)
    8000398c:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003990:	04c56783          	lwu	a5,76(a0)
    80003994:	e99c                	sd	a5,16(a1)
}
    80003996:	60a2                	ld	ra,8(sp)
    80003998:	6402                	ld	s0,0(sp)
    8000399a:	0141                	addi	sp,sp,16
    8000399c:	8082                	ret

000000008000399e <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000399e:	457c                	lw	a5,76(a0)
    800039a0:	10d7e063          	bltu	a5,a3,80003aa0 <readi+0x102>
{
    800039a4:	7159                	addi	sp,sp,-112
    800039a6:	f486                	sd	ra,104(sp)
    800039a8:	f0a2                	sd	s0,96(sp)
    800039aa:	eca6                	sd	s1,88(sp)
    800039ac:	e0d2                	sd	s4,64(sp)
    800039ae:	fc56                	sd	s5,56(sp)
    800039b0:	f85a                	sd	s6,48(sp)
    800039b2:	f45e                	sd	s7,40(sp)
    800039b4:	1880                	addi	s0,sp,112
    800039b6:	8b2a                	mv	s6,a0
    800039b8:	8bae                	mv	s7,a1
    800039ba:	8a32                	mv	s4,a2
    800039bc:	84b6                	mv	s1,a3
    800039be:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    800039c0:	9f35                	addw	a4,a4,a3
    return 0;
    800039c2:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    800039c4:	0cd76563          	bltu	a4,a3,80003a8e <readi+0xf0>
    800039c8:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    800039ca:	00e7f463          	bgeu	a5,a4,800039d2 <readi+0x34>
    n = ip->size - off;
    800039ce:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800039d2:	0a0a8563          	beqz	s5,80003a7c <readi+0xde>
    800039d6:	e8ca                	sd	s2,80(sp)
    800039d8:	f062                	sd	s8,32(sp)
    800039da:	ec66                	sd	s9,24(sp)
    800039dc:	e86a                	sd	s10,16(sp)
    800039de:	e46e                	sd	s11,8(sp)
    800039e0:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800039e2:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800039e6:	5c7d                	li	s8,-1
    800039e8:	a82d                	j	80003a22 <readi+0x84>
    800039ea:	020d1d93          	slli	s11,s10,0x20
    800039ee:	020ddd93          	srli	s11,s11,0x20
    800039f2:	05890613          	addi	a2,s2,88
    800039f6:	86ee                	mv	a3,s11
    800039f8:	963e                	add	a2,a2,a5
    800039fa:	85d2                	mv	a1,s4
    800039fc:	855e                	mv	a0,s7
    800039fe:	fffff097          	auipc	ra,0xfffff
    80003a02:	b16080e7          	jalr	-1258(ra) # 80002514 <either_copyout>
    80003a06:	05850963          	beq	a0,s8,80003a58 <readi+0xba>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003a0a:	854a                	mv	a0,s2
    80003a0c:	fffff097          	auipc	ra,0xfffff
    80003a10:	5f8080e7          	jalr	1528(ra) # 80003004 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003a14:	013d09bb          	addw	s3,s10,s3
    80003a18:	009d04bb          	addw	s1,s10,s1
    80003a1c:	9a6e                	add	s4,s4,s11
    80003a1e:	0559f963          	bgeu	s3,s5,80003a70 <readi+0xd2>
    uint addr = bmap(ip, off/BSIZE);
    80003a22:	00a4d59b          	srliw	a1,s1,0xa
    80003a26:	855a                	mv	a0,s6
    80003a28:	00000097          	auipc	ra,0x0
    80003a2c:	89e080e7          	jalr	-1890(ra) # 800032c6 <bmap>
    80003a30:	85aa                	mv	a1,a0
    if(addr == 0)
    80003a32:	c539                	beqz	a0,80003a80 <readi+0xe2>
    bp = bread(ip->dev, addr);
    80003a34:	000b2503          	lw	a0,0(s6)
    80003a38:	fffff097          	auipc	ra,0xfffff
    80003a3c:	49c080e7          	jalr	1180(ra) # 80002ed4 <bread>
    80003a40:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003a42:	3ff4f793          	andi	a5,s1,1023
    80003a46:	40fc873b          	subw	a4,s9,a5
    80003a4a:	413a86bb          	subw	a3,s5,s3
    80003a4e:	8d3a                	mv	s10,a4
    80003a50:	f8e6fde3          	bgeu	a3,a4,800039ea <readi+0x4c>
    80003a54:	8d36                	mv	s10,a3
    80003a56:	bf51                	j	800039ea <readi+0x4c>
      brelse(bp);
    80003a58:	854a                	mv	a0,s2
    80003a5a:	fffff097          	auipc	ra,0xfffff
    80003a5e:	5aa080e7          	jalr	1450(ra) # 80003004 <brelse>
      tot = -1;
    80003a62:	59fd                	li	s3,-1
      break;
    80003a64:	6946                	ld	s2,80(sp)
    80003a66:	7c02                	ld	s8,32(sp)
    80003a68:	6ce2                	ld	s9,24(sp)
    80003a6a:	6d42                	ld	s10,16(sp)
    80003a6c:	6da2                	ld	s11,8(sp)
    80003a6e:	a831                	j	80003a8a <readi+0xec>
    80003a70:	6946                	ld	s2,80(sp)
    80003a72:	7c02                	ld	s8,32(sp)
    80003a74:	6ce2                	ld	s9,24(sp)
    80003a76:	6d42                	ld	s10,16(sp)
    80003a78:	6da2                	ld	s11,8(sp)
    80003a7a:	a801                	j	80003a8a <readi+0xec>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003a7c:	89d6                	mv	s3,s5
    80003a7e:	a031                	j	80003a8a <readi+0xec>
    80003a80:	6946                	ld	s2,80(sp)
    80003a82:	7c02                	ld	s8,32(sp)
    80003a84:	6ce2                	ld	s9,24(sp)
    80003a86:	6d42                	ld	s10,16(sp)
    80003a88:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003a8a:	854e                	mv	a0,s3
    80003a8c:	69a6                	ld	s3,72(sp)
}
    80003a8e:	70a6                	ld	ra,104(sp)
    80003a90:	7406                	ld	s0,96(sp)
    80003a92:	64e6                	ld	s1,88(sp)
    80003a94:	6a06                	ld	s4,64(sp)
    80003a96:	7ae2                	ld	s5,56(sp)
    80003a98:	7b42                	ld	s6,48(sp)
    80003a9a:	7ba2                	ld	s7,40(sp)
    80003a9c:	6165                	addi	sp,sp,112
    80003a9e:	8082                	ret
    return 0;
    80003aa0:	4501                	li	a0,0
}
    80003aa2:	8082                	ret

0000000080003aa4 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003aa4:	457c                	lw	a5,76(a0)
    80003aa6:	10d7e963          	bltu	a5,a3,80003bb8 <writei+0x114>
{
    80003aaa:	7159                	addi	sp,sp,-112
    80003aac:	f486                	sd	ra,104(sp)
    80003aae:	f0a2                	sd	s0,96(sp)
    80003ab0:	e8ca                	sd	s2,80(sp)
    80003ab2:	e0d2                	sd	s4,64(sp)
    80003ab4:	fc56                	sd	s5,56(sp)
    80003ab6:	f85a                	sd	s6,48(sp)
    80003ab8:	f45e                	sd	s7,40(sp)
    80003aba:	1880                	addi	s0,sp,112
    80003abc:	8aaa                	mv	s5,a0
    80003abe:	8bae                	mv	s7,a1
    80003ac0:	8a32                	mv	s4,a2
    80003ac2:	8936                	mv	s2,a3
    80003ac4:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003ac6:	00e687bb          	addw	a5,a3,a4
    80003aca:	0ed7e963          	bltu	a5,a3,80003bbc <writei+0x118>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003ace:	00043737          	lui	a4,0x43
    80003ad2:	0ef76763          	bltu	a4,a5,80003bc0 <writei+0x11c>
    80003ad6:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003ad8:	0c0b0863          	beqz	s6,80003ba8 <writei+0x104>
    80003adc:	eca6                	sd	s1,88(sp)
    80003ade:	f062                	sd	s8,32(sp)
    80003ae0:	ec66                	sd	s9,24(sp)
    80003ae2:	e86a                	sd	s10,16(sp)
    80003ae4:	e46e                	sd	s11,8(sp)
    80003ae6:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003ae8:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003aec:	5c7d                	li	s8,-1
    80003aee:	a091                	j	80003b32 <writei+0x8e>
    80003af0:	020d1d93          	slli	s11,s10,0x20
    80003af4:	020ddd93          	srli	s11,s11,0x20
    80003af8:	05848513          	addi	a0,s1,88
    80003afc:	86ee                	mv	a3,s11
    80003afe:	8652                	mv	a2,s4
    80003b00:	85de                	mv	a1,s7
    80003b02:	953e                	add	a0,a0,a5
    80003b04:	fffff097          	auipc	ra,0xfffff
    80003b08:	a66080e7          	jalr	-1434(ra) # 8000256a <either_copyin>
    80003b0c:	05850e63          	beq	a0,s8,80003b68 <writei+0xc4>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003b10:	8526                	mv	a0,s1
    80003b12:	00000097          	auipc	ra,0x0
    80003b16:	798080e7          	jalr	1944(ra) # 800042aa <log_write>
    brelse(bp);
    80003b1a:	8526                	mv	a0,s1
    80003b1c:	fffff097          	auipc	ra,0xfffff
    80003b20:	4e8080e7          	jalr	1256(ra) # 80003004 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003b24:	013d09bb          	addw	s3,s10,s3
    80003b28:	012d093b          	addw	s2,s10,s2
    80003b2c:	9a6e                	add	s4,s4,s11
    80003b2e:	0569f263          	bgeu	s3,s6,80003b72 <writei+0xce>
    uint addr = bmap(ip, off/BSIZE);
    80003b32:	00a9559b          	srliw	a1,s2,0xa
    80003b36:	8556                	mv	a0,s5
    80003b38:	fffff097          	auipc	ra,0xfffff
    80003b3c:	78e080e7          	jalr	1934(ra) # 800032c6 <bmap>
    80003b40:	85aa                	mv	a1,a0
    if(addr == 0)
    80003b42:	c905                	beqz	a0,80003b72 <writei+0xce>
    bp = bread(ip->dev, addr);
    80003b44:	000aa503          	lw	a0,0(s5)
    80003b48:	fffff097          	auipc	ra,0xfffff
    80003b4c:	38c080e7          	jalr	908(ra) # 80002ed4 <bread>
    80003b50:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003b52:	3ff97793          	andi	a5,s2,1023
    80003b56:	40fc873b          	subw	a4,s9,a5
    80003b5a:	413b06bb          	subw	a3,s6,s3
    80003b5e:	8d3a                	mv	s10,a4
    80003b60:	f8e6f8e3          	bgeu	a3,a4,80003af0 <writei+0x4c>
    80003b64:	8d36                	mv	s10,a3
    80003b66:	b769                	j	80003af0 <writei+0x4c>
      brelse(bp);
    80003b68:	8526                	mv	a0,s1
    80003b6a:	fffff097          	auipc	ra,0xfffff
    80003b6e:	49a080e7          	jalr	1178(ra) # 80003004 <brelse>
  }

  if(off > ip->size)
    80003b72:	04caa783          	lw	a5,76(s5)
    80003b76:	0327fb63          	bgeu	a5,s2,80003bac <writei+0x108>
    ip->size = off;
    80003b7a:	052aa623          	sw	s2,76(s5)
    80003b7e:	64e6                	ld	s1,88(sp)
    80003b80:	7c02                	ld	s8,32(sp)
    80003b82:	6ce2                	ld	s9,24(sp)
    80003b84:	6d42                	ld	s10,16(sp)
    80003b86:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003b88:	8556                	mv	a0,s5
    80003b8a:	00000097          	auipc	ra,0x0
    80003b8e:	a8c080e7          	jalr	-1396(ra) # 80003616 <iupdate>

  return tot;
    80003b92:	854e                	mv	a0,s3
    80003b94:	69a6                	ld	s3,72(sp)
}
    80003b96:	70a6                	ld	ra,104(sp)
    80003b98:	7406                	ld	s0,96(sp)
    80003b9a:	6946                	ld	s2,80(sp)
    80003b9c:	6a06                	ld	s4,64(sp)
    80003b9e:	7ae2                	ld	s5,56(sp)
    80003ba0:	7b42                	ld	s6,48(sp)
    80003ba2:	7ba2                	ld	s7,40(sp)
    80003ba4:	6165                	addi	sp,sp,112
    80003ba6:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003ba8:	89da                	mv	s3,s6
    80003baa:	bff9                	j	80003b88 <writei+0xe4>
    80003bac:	64e6                	ld	s1,88(sp)
    80003bae:	7c02                	ld	s8,32(sp)
    80003bb0:	6ce2                	ld	s9,24(sp)
    80003bb2:	6d42                	ld	s10,16(sp)
    80003bb4:	6da2                	ld	s11,8(sp)
    80003bb6:	bfc9                	j	80003b88 <writei+0xe4>
    return -1;
    80003bb8:	557d                	li	a0,-1
}
    80003bba:	8082                	ret
    return -1;
    80003bbc:	557d                	li	a0,-1
    80003bbe:	bfe1                	j	80003b96 <writei+0xf2>
    return -1;
    80003bc0:	557d                	li	a0,-1
    80003bc2:	bfd1                	j	80003b96 <writei+0xf2>

0000000080003bc4 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003bc4:	1141                	addi	sp,sp,-16
    80003bc6:	e406                	sd	ra,8(sp)
    80003bc8:	e022                	sd	s0,0(sp)
    80003bca:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003bcc:	4639                	li	a2,14
    80003bce:	ffffd097          	auipc	ra,0xffffd
    80003bd2:	244080e7          	jalr	580(ra) # 80000e12 <strncmp>
}
    80003bd6:	60a2                	ld	ra,8(sp)
    80003bd8:	6402                	ld	s0,0(sp)
    80003bda:	0141                	addi	sp,sp,16
    80003bdc:	8082                	ret

0000000080003bde <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003bde:	711d                	addi	sp,sp,-96
    80003be0:	ec86                	sd	ra,88(sp)
    80003be2:	e8a2                	sd	s0,80(sp)
    80003be4:	e4a6                	sd	s1,72(sp)
    80003be6:	e0ca                	sd	s2,64(sp)
    80003be8:	fc4e                	sd	s3,56(sp)
    80003bea:	f852                	sd	s4,48(sp)
    80003bec:	f456                	sd	s5,40(sp)
    80003bee:	f05a                	sd	s6,32(sp)
    80003bf0:	ec5e                	sd	s7,24(sp)
    80003bf2:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003bf4:	04451703          	lh	a4,68(a0)
    80003bf8:	4785                	li	a5,1
    80003bfa:	00f71f63          	bne	a4,a5,80003c18 <dirlookup+0x3a>
    80003bfe:	892a                	mv	s2,a0
    80003c00:	8aae                	mv	s5,a1
    80003c02:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c04:	457c                	lw	a5,76(a0)
    80003c06:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c08:	fa040a13          	addi	s4,s0,-96
    80003c0c:	49c1                	li	s3,16
      panic("dirlookup read");
    if(de.inum == 0)
      continue;
    if(namecmp(name, de.name) == 0){
    80003c0e:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003c12:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c14:	e79d                	bnez	a5,80003c42 <dirlookup+0x64>
    80003c16:	a88d                	j	80003c88 <dirlookup+0xaa>
    panic("dirlookup not DIR");
    80003c18:	00005517          	auipc	a0,0x5
    80003c1c:	8c050513          	addi	a0,a0,-1856 # 800084d8 <etext+0x4d8>
    80003c20:	ffffd097          	auipc	ra,0xffffd
    80003c24:	940080e7          	jalr	-1728(ra) # 80000560 <panic>
      panic("dirlookup read");
    80003c28:	00005517          	auipc	a0,0x5
    80003c2c:	8c850513          	addi	a0,a0,-1848 # 800084f0 <etext+0x4f0>
    80003c30:	ffffd097          	auipc	ra,0xffffd
    80003c34:	930080e7          	jalr	-1744(ra) # 80000560 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c38:	24c1                	addiw	s1,s1,16
    80003c3a:	04c92783          	lw	a5,76(s2)
    80003c3e:	04f4f463          	bgeu	s1,a5,80003c86 <dirlookup+0xa8>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c42:	874e                	mv	a4,s3
    80003c44:	86a6                	mv	a3,s1
    80003c46:	8652                	mv	a2,s4
    80003c48:	4581                	li	a1,0
    80003c4a:	854a                	mv	a0,s2
    80003c4c:	00000097          	auipc	ra,0x0
    80003c50:	d52080e7          	jalr	-686(ra) # 8000399e <readi>
    80003c54:	fd351ae3          	bne	a0,s3,80003c28 <dirlookup+0x4a>
    if(de.inum == 0)
    80003c58:	fa045783          	lhu	a5,-96(s0)
    80003c5c:	dff1                	beqz	a5,80003c38 <dirlookup+0x5a>
    if(namecmp(name, de.name) == 0){
    80003c5e:	85da                	mv	a1,s6
    80003c60:	8556                	mv	a0,s5
    80003c62:	00000097          	auipc	ra,0x0
    80003c66:	f62080e7          	jalr	-158(ra) # 80003bc4 <namecmp>
    80003c6a:	f579                	bnez	a0,80003c38 <dirlookup+0x5a>
      if(poff)
    80003c6c:	000b8463          	beqz	s7,80003c74 <dirlookup+0x96>
        *poff = off;
    80003c70:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003c74:	fa045583          	lhu	a1,-96(s0)
    80003c78:	00092503          	lw	a0,0(s2)
    80003c7c:	fffff097          	auipc	ra,0xfffff
    80003c80:	726080e7          	jalr	1830(ra) # 800033a2 <iget>
    80003c84:	a011                	j	80003c88 <dirlookup+0xaa>
  return 0;
    80003c86:	4501                	li	a0,0
}
    80003c88:	60e6                	ld	ra,88(sp)
    80003c8a:	6446                	ld	s0,80(sp)
    80003c8c:	64a6                	ld	s1,72(sp)
    80003c8e:	6906                	ld	s2,64(sp)
    80003c90:	79e2                	ld	s3,56(sp)
    80003c92:	7a42                	ld	s4,48(sp)
    80003c94:	7aa2                	ld	s5,40(sp)
    80003c96:	7b02                	ld	s6,32(sp)
    80003c98:	6be2                	ld	s7,24(sp)
    80003c9a:	6125                	addi	sp,sp,96
    80003c9c:	8082                	ret

0000000080003c9e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003c9e:	711d                	addi	sp,sp,-96
    80003ca0:	ec86                	sd	ra,88(sp)
    80003ca2:	e8a2                	sd	s0,80(sp)
    80003ca4:	e4a6                	sd	s1,72(sp)
    80003ca6:	e0ca                	sd	s2,64(sp)
    80003ca8:	fc4e                	sd	s3,56(sp)
    80003caa:	f852                	sd	s4,48(sp)
    80003cac:	f456                	sd	s5,40(sp)
    80003cae:	f05a                	sd	s6,32(sp)
    80003cb0:	ec5e                	sd	s7,24(sp)
    80003cb2:	e862                	sd	s8,16(sp)
    80003cb4:	e466                	sd	s9,8(sp)
    80003cb6:	e06a                	sd	s10,0(sp)
    80003cb8:	1080                	addi	s0,sp,96
    80003cba:	84aa                	mv	s1,a0
    80003cbc:	8b2e                	mv	s6,a1
    80003cbe:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003cc0:	00054703          	lbu	a4,0(a0)
    80003cc4:	02f00793          	li	a5,47
    80003cc8:	02f70363          	beq	a4,a5,80003cee <namex+0x50>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003ccc:	ffffe097          	auipc	ra,0xffffe
    80003cd0:	d9c080e7          	jalr	-612(ra) # 80001a68 <myproc>
    80003cd4:	15053503          	ld	a0,336(a0)
    80003cd8:	00000097          	auipc	ra,0x0
    80003cdc:	9cc080e7          	jalr	-1588(ra) # 800036a4 <idup>
    80003ce0:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003ce2:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80003ce6:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003ce8:	4cb9                	li	s9,14

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003cea:	4b85                	li	s7,1
    80003cec:	a87d                	j	80003daa <namex+0x10c>
    ip = iget(ROOTDEV, ROOTINO);
    80003cee:	4585                	li	a1,1
    80003cf0:	852e                	mv	a0,a1
    80003cf2:	fffff097          	auipc	ra,0xfffff
    80003cf6:	6b0080e7          	jalr	1712(ra) # 800033a2 <iget>
    80003cfa:	8a2a                	mv	s4,a0
    80003cfc:	b7dd                	j	80003ce2 <namex+0x44>
      iunlockput(ip);
    80003cfe:	8552                	mv	a0,s4
    80003d00:	00000097          	auipc	ra,0x0
    80003d04:	c48080e7          	jalr	-952(ra) # 80003948 <iunlockput>
      return 0;
    80003d08:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003d0a:	8552                	mv	a0,s4
    80003d0c:	60e6                	ld	ra,88(sp)
    80003d0e:	6446                	ld	s0,80(sp)
    80003d10:	64a6                	ld	s1,72(sp)
    80003d12:	6906                	ld	s2,64(sp)
    80003d14:	79e2                	ld	s3,56(sp)
    80003d16:	7a42                	ld	s4,48(sp)
    80003d18:	7aa2                	ld	s5,40(sp)
    80003d1a:	7b02                	ld	s6,32(sp)
    80003d1c:	6be2                	ld	s7,24(sp)
    80003d1e:	6c42                	ld	s8,16(sp)
    80003d20:	6ca2                	ld	s9,8(sp)
    80003d22:	6d02                	ld	s10,0(sp)
    80003d24:	6125                	addi	sp,sp,96
    80003d26:	8082                	ret
      iunlock(ip);
    80003d28:	8552                	mv	a0,s4
    80003d2a:	00000097          	auipc	ra,0x0
    80003d2e:	a7e080e7          	jalr	-1410(ra) # 800037a8 <iunlock>
      return ip;
    80003d32:	bfe1                	j	80003d0a <namex+0x6c>
      iunlockput(ip);
    80003d34:	8552                	mv	a0,s4
    80003d36:	00000097          	auipc	ra,0x0
    80003d3a:	c12080e7          	jalr	-1006(ra) # 80003948 <iunlockput>
      return 0;
    80003d3e:	8a4e                	mv	s4,s3
    80003d40:	b7e9                	j	80003d0a <namex+0x6c>
  len = path - s;
    80003d42:	40998633          	sub	a2,s3,s1
    80003d46:	00060d1b          	sext.w	s10,a2
  if(len >= DIRSIZ)
    80003d4a:	09ac5863          	bge	s8,s10,80003dda <namex+0x13c>
    memmove(name, s, DIRSIZ);
    80003d4e:	8666                	mv	a2,s9
    80003d50:	85a6                	mv	a1,s1
    80003d52:	8556                	mv	a0,s5
    80003d54:	ffffd097          	auipc	ra,0xffffd
    80003d58:	046080e7          	jalr	70(ra) # 80000d9a <memmove>
    80003d5c:	84ce                	mv	s1,s3
  while(*path == '/')
    80003d5e:	0004c783          	lbu	a5,0(s1)
    80003d62:	01279763          	bne	a5,s2,80003d70 <namex+0xd2>
    path++;
    80003d66:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003d68:	0004c783          	lbu	a5,0(s1)
    80003d6c:	ff278de3          	beq	a5,s2,80003d66 <namex+0xc8>
    ilock(ip);
    80003d70:	8552                	mv	a0,s4
    80003d72:	00000097          	auipc	ra,0x0
    80003d76:	970080e7          	jalr	-1680(ra) # 800036e2 <ilock>
    if(ip->type != T_DIR){
    80003d7a:	044a1783          	lh	a5,68(s4)
    80003d7e:	f97790e3          	bne	a5,s7,80003cfe <namex+0x60>
    if(nameiparent && *path == '\0'){
    80003d82:	000b0563          	beqz	s6,80003d8c <namex+0xee>
    80003d86:	0004c783          	lbu	a5,0(s1)
    80003d8a:	dfd9                	beqz	a5,80003d28 <namex+0x8a>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003d8c:	4601                	li	a2,0
    80003d8e:	85d6                	mv	a1,s5
    80003d90:	8552                	mv	a0,s4
    80003d92:	00000097          	auipc	ra,0x0
    80003d96:	e4c080e7          	jalr	-436(ra) # 80003bde <dirlookup>
    80003d9a:	89aa                	mv	s3,a0
    80003d9c:	dd41                	beqz	a0,80003d34 <namex+0x96>
    iunlockput(ip);
    80003d9e:	8552                	mv	a0,s4
    80003da0:	00000097          	auipc	ra,0x0
    80003da4:	ba8080e7          	jalr	-1112(ra) # 80003948 <iunlockput>
    ip = next;
    80003da8:	8a4e                	mv	s4,s3
  while(*path == '/')
    80003daa:	0004c783          	lbu	a5,0(s1)
    80003dae:	01279763          	bne	a5,s2,80003dbc <namex+0x11e>
    path++;
    80003db2:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003db4:	0004c783          	lbu	a5,0(s1)
    80003db8:	ff278de3          	beq	a5,s2,80003db2 <namex+0x114>
  if(*path == 0)
    80003dbc:	cb9d                	beqz	a5,80003df2 <namex+0x154>
  while(*path != '/' && *path != 0)
    80003dbe:	0004c783          	lbu	a5,0(s1)
    80003dc2:	89a6                	mv	s3,s1
  len = path - s;
    80003dc4:	4d01                	li	s10,0
    80003dc6:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80003dc8:	01278963          	beq	a5,s2,80003dda <namex+0x13c>
    80003dcc:	dbbd                	beqz	a5,80003d42 <namex+0xa4>
    path++;
    80003dce:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80003dd0:	0009c783          	lbu	a5,0(s3)
    80003dd4:	ff279ce3          	bne	a5,s2,80003dcc <namex+0x12e>
    80003dd8:	b7ad                	j	80003d42 <namex+0xa4>
    memmove(name, s, len);
    80003dda:	2601                	sext.w	a2,a2
    80003ddc:	85a6                	mv	a1,s1
    80003dde:	8556                	mv	a0,s5
    80003de0:	ffffd097          	auipc	ra,0xffffd
    80003de4:	fba080e7          	jalr	-70(ra) # 80000d9a <memmove>
    name[len] = 0;
    80003de8:	9d56                	add	s10,s10,s5
    80003dea:	000d0023          	sb	zero,0(s10)
    80003dee:	84ce                	mv	s1,s3
    80003df0:	b7bd                	j	80003d5e <namex+0xc0>
  if(nameiparent){
    80003df2:	f00b0ce3          	beqz	s6,80003d0a <namex+0x6c>
    iput(ip);
    80003df6:	8552                	mv	a0,s4
    80003df8:	00000097          	auipc	ra,0x0
    80003dfc:	aa8080e7          	jalr	-1368(ra) # 800038a0 <iput>
    return 0;
    80003e00:	4a01                	li	s4,0
    80003e02:	b721                	j	80003d0a <namex+0x6c>

0000000080003e04 <dirlink>:
{
    80003e04:	715d                	addi	sp,sp,-80
    80003e06:	e486                	sd	ra,72(sp)
    80003e08:	e0a2                	sd	s0,64(sp)
    80003e0a:	f84a                	sd	s2,48(sp)
    80003e0c:	ec56                	sd	s5,24(sp)
    80003e0e:	e85a                	sd	s6,16(sp)
    80003e10:	0880                	addi	s0,sp,80
    80003e12:	892a                	mv	s2,a0
    80003e14:	8aae                	mv	s5,a1
    80003e16:	8b32                	mv	s6,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003e18:	4601                	li	a2,0
    80003e1a:	00000097          	auipc	ra,0x0
    80003e1e:	dc4080e7          	jalr	-572(ra) # 80003bde <dirlookup>
    80003e22:	e129                	bnez	a0,80003e64 <dirlink+0x60>
    80003e24:	fc26                	sd	s1,56(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003e26:	04c92483          	lw	s1,76(s2)
    80003e2a:	cca9                	beqz	s1,80003e84 <dirlink+0x80>
    80003e2c:	f44e                	sd	s3,40(sp)
    80003e2e:	f052                	sd	s4,32(sp)
    80003e30:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e32:	fb040a13          	addi	s4,s0,-80
    80003e36:	49c1                	li	s3,16
    80003e38:	874e                	mv	a4,s3
    80003e3a:	86a6                	mv	a3,s1
    80003e3c:	8652                	mv	a2,s4
    80003e3e:	4581                	li	a1,0
    80003e40:	854a                	mv	a0,s2
    80003e42:	00000097          	auipc	ra,0x0
    80003e46:	b5c080e7          	jalr	-1188(ra) # 8000399e <readi>
    80003e4a:	03351363          	bne	a0,s3,80003e70 <dirlink+0x6c>
    if(de.inum == 0)
    80003e4e:	fb045783          	lhu	a5,-80(s0)
    80003e52:	c79d                	beqz	a5,80003e80 <dirlink+0x7c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003e54:	24c1                	addiw	s1,s1,16
    80003e56:	04c92783          	lw	a5,76(s2)
    80003e5a:	fcf4efe3          	bltu	s1,a5,80003e38 <dirlink+0x34>
    80003e5e:	79a2                	ld	s3,40(sp)
    80003e60:	7a02                	ld	s4,32(sp)
    80003e62:	a00d                	j	80003e84 <dirlink+0x80>
    iput(ip);
    80003e64:	00000097          	auipc	ra,0x0
    80003e68:	a3c080e7          	jalr	-1476(ra) # 800038a0 <iput>
    return -1;
    80003e6c:	557d                	li	a0,-1
    80003e6e:	a0a9                	j	80003eb8 <dirlink+0xb4>
      panic("dirlink read");
    80003e70:	00004517          	auipc	a0,0x4
    80003e74:	69050513          	addi	a0,a0,1680 # 80008500 <etext+0x500>
    80003e78:	ffffc097          	auipc	ra,0xffffc
    80003e7c:	6e8080e7          	jalr	1768(ra) # 80000560 <panic>
    80003e80:	79a2                	ld	s3,40(sp)
    80003e82:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003e84:	4639                	li	a2,14
    80003e86:	85d6                	mv	a1,s5
    80003e88:	fb240513          	addi	a0,s0,-78
    80003e8c:	ffffd097          	auipc	ra,0xffffd
    80003e90:	fc0080e7          	jalr	-64(ra) # 80000e4c <strncpy>
  de.inum = inum;
    80003e94:	fb641823          	sh	s6,-80(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e98:	4741                	li	a4,16
    80003e9a:	86a6                	mv	a3,s1
    80003e9c:	fb040613          	addi	a2,s0,-80
    80003ea0:	4581                	li	a1,0
    80003ea2:	854a                	mv	a0,s2
    80003ea4:	00000097          	auipc	ra,0x0
    80003ea8:	c00080e7          	jalr	-1024(ra) # 80003aa4 <writei>
    80003eac:	1541                	addi	a0,a0,-16
    80003eae:	00a03533          	snez	a0,a0
    80003eb2:	40a0053b          	negw	a0,a0
    80003eb6:	74e2                	ld	s1,56(sp)
}
    80003eb8:	60a6                	ld	ra,72(sp)
    80003eba:	6406                	ld	s0,64(sp)
    80003ebc:	7942                	ld	s2,48(sp)
    80003ebe:	6ae2                	ld	s5,24(sp)
    80003ec0:	6b42                	ld	s6,16(sp)
    80003ec2:	6161                	addi	sp,sp,80
    80003ec4:	8082                	ret

0000000080003ec6 <namei>:

struct inode*
namei(char *path)
{
    80003ec6:	1101                	addi	sp,sp,-32
    80003ec8:	ec06                	sd	ra,24(sp)
    80003eca:	e822                	sd	s0,16(sp)
    80003ecc:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003ece:	fe040613          	addi	a2,s0,-32
    80003ed2:	4581                	li	a1,0
    80003ed4:	00000097          	auipc	ra,0x0
    80003ed8:	dca080e7          	jalr	-566(ra) # 80003c9e <namex>
}
    80003edc:	60e2                	ld	ra,24(sp)
    80003ede:	6442                	ld	s0,16(sp)
    80003ee0:	6105                	addi	sp,sp,32
    80003ee2:	8082                	ret

0000000080003ee4 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003ee4:	1141                	addi	sp,sp,-16
    80003ee6:	e406                	sd	ra,8(sp)
    80003ee8:	e022                	sd	s0,0(sp)
    80003eea:	0800                	addi	s0,sp,16
    80003eec:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003eee:	4585                	li	a1,1
    80003ef0:	00000097          	auipc	ra,0x0
    80003ef4:	dae080e7          	jalr	-594(ra) # 80003c9e <namex>
}
    80003ef8:	60a2                	ld	ra,8(sp)
    80003efa:	6402                	ld	s0,0(sp)
    80003efc:	0141                	addi	sp,sp,16
    80003efe:	8082                	ret

0000000080003f00 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003f00:	1101                	addi	sp,sp,-32
    80003f02:	ec06                	sd	ra,24(sp)
    80003f04:	e822                	sd	s0,16(sp)
    80003f06:	e426                	sd	s1,8(sp)
    80003f08:	e04a                	sd	s2,0(sp)
    80003f0a:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003f0c:	0001d917          	auipc	s2,0x1d
    80003f10:	bf490913          	addi	s2,s2,-1036 # 80020b00 <log>
    80003f14:	01892583          	lw	a1,24(s2)
    80003f18:	02892503          	lw	a0,40(s2)
    80003f1c:	fffff097          	auipc	ra,0xfffff
    80003f20:	fb8080e7          	jalr	-72(ra) # 80002ed4 <bread>
    80003f24:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003f26:	02c92603          	lw	a2,44(s2)
    80003f2a:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003f2c:	00c05f63          	blez	a2,80003f4a <write_head+0x4a>
    80003f30:	0001d717          	auipc	a4,0x1d
    80003f34:	c0070713          	addi	a4,a4,-1024 # 80020b30 <log+0x30>
    80003f38:	87aa                	mv	a5,a0
    80003f3a:	060a                	slli	a2,a2,0x2
    80003f3c:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003f3e:	4314                	lw	a3,0(a4)
    80003f40:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003f42:	0711                	addi	a4,a4,4
    80003f44:	0791                	addi	a5,a5,4
    80003f46:	fec79ce3          	bne	a5,a2,80003f3e <write_head+0x3e>
  }
  bwrite(buf);
    80003f4a:	8526                	mv	a0,s1
    80003f4c:	fffff097          	auipc	ra,0xfffff
    80003f50:	07a080e7          	jalr	122(ra) # 80002fc6 <bwrite>
  brelse(buf);
    80003f54:	8526                	mv	a0,s1
    80003f56:	fffff097          	auipc	ra,0xfffff
    80003f5a:	0ae080e7          	jalr	174(ra) # 80003004 <brelse>
}
    80003f5e:	60e2                	ld	ra,24(sp)
    80003f60:	6442                	ld	s0,16(sp)
    80003f62:	64a2                	ld	s1,8(sp)
    80003f64:	6902                	ld	s2,0(sp)
    80003f66:	6105                	addi	sp,sp,32
    80003f68:	8082                	ret

0000000080003f6a <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f6a:	0001d797          	auipc	a5,0x1d
    80003f6e:	bc27a783          	lw	a5,-1086(a5) # 80020b2c <log+0x2c>
    80003f72:	0cf05063          	blez	a5,80004032 <install_trans+0xc8>
{
    80003f76:	715d                	addi	sp,sp,-80
    80003f78:	e486                	sd	ra,72(sp)
    80003f7a:	e0a2                	sd	s0,64(sp)
    80003f7c:	fc26                	sd	s1,56(sp)
    80003f7e:	f84a                	sd	s2,48(sp)
    80003f80:	f44e                	sd	s3,40(sp)
    80003f82:	f052                	sd	s4,32(sp)
    80003f84:	ec56                	sd	s5,24(sp)
    80003f86:	e85a                	sd	s6,16(sp)
    80003f88:	e45e                	sd	s7,8(sp)
    80003f8a:	0880                	addi	s0,sp,80
    80003f8c:	8b2a                	mv	s6,a0
    80003f8e:	0001da97          	auipc	s5,0x1d
    80003f92:	ba2a8a93          	addi	s5,s5,-1118 # 80020b30 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f96:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003f98:	0001d997          	auipc	s3,0x1d
    80003f9c:	b6898993          	addi	s3,s3,-1176 # 80020b00 <log>
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003fa0:	40000b93          	li	s7,1024
    80003fa4:	a00d                	j	80003fc6 <install_trans+0x5c>
    brelse(lbuf);
    80003fa6:	854a                	mv	a0,s2
    80003fa8:	fffff097          	auipc	ra,0xfffff
    80003fac:	05c080e7          	jalr	92(ra) # 80003004 <brelse>
    brelse(dbuf);
    80003fb0:	8526                	mv	a0,s1
    80003fb2:	fffff097          	auipc	ra,0xfffff
    80003fb6:	052080e7          	jalr	82(ra) # 80003004 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003fba:	2a05                	addiw	s4,s4,1
    80003fbc:	0a91                	addi	s5,s5,4
    80003fbe:	02c9a783          	lw	a5,44(s3)
    80003fc2:	04fa5d63          	bge	s4,a5,8000401c <install_trans+0xb2>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003fc6:	0189a583          	lw	a1,24(s3)
    80003fca:	014585bb          	addw	a1,a1,s4
    80003fce:	2585                	addiw	a1,a1,1
    80003fd0:	0289a503          	lw	a0,40(s3)
    80003fd4:	fffff097          	auipc	ra,0xfffff
    80003fd8:	f00080e7          	jalr	-256(ra) # 80002ed4 <bread>
    80003fdc:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003fde:	000aa583          	lw	a1,0(s5)
    80003fe2:	0289a503          	lw	a0,40(s3)
    80003fe6:	fffff097          	auipc	ra,0xfffff
    80003fea:	eee080e7          	jalr	-274(ra) # 80002ed4 <bread>
    80003fee:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003ff0:	865e                	mv	a2,s7
    80003ff2:	05890593          	addi	a1,s2,88
    80003ff6:	05850513          	addi	a0,a0,88
    80003ffa:	ffffd097          	auipc	ra,0xffffd
    80003ffe:	da0080e7          	jalr	-608(ra) # 80000d9a <memmove>
    bwrite(dbuf);  // write dst to disk
    80004002:	8526                	mv	a0,s1
    80004004:	fffff097          	auipc	ra,0xfffff
    80004008:	fc2080e7          	jalr	-62(ra) # 80002fc6 <bwrite>
    if(recovering == 0)
    8000400c:	f80b1de3          	bnez	s6,80003fa6 <install_trans+0x3c>
      bunpin(dbuf);
    80004010:	8526                	mv	a0,s1
    80004012:	fffff097          	auipc	ra,0xfffff
    80004016:	0c6080e7          	jalr	198(ra) # 800030d8 <bunpin>
    8000401a:	b771                	j	80003fa6 <install_trans+0x3c>
}
    8000401c:	60a6                	ld	ra,72(sp)
    8000401e:	6406                	ld	s0,64(sp)
    80004020:	74e2                	ld	s1,56(sp)
    80004022:	7942                	ld	s2,48(sp)
    80004024:	79a2                	ld	s3,40(sp)
    80004026:	7a02                	ld	s4,32(sp)
    80004028:	6ae2                	ld	s5,24(sp)
    8000402a:	6b42                	ld	s6,16(sp)
    8000402c:	6ba2                	ld	s7,8(sp)
    8000402e:	6161                	addi	sp,sp,80
    80004030:	8082                	ret
    80004032:	8082                	ret

0000000080004034 <initlog>:
{
    80004034:	7179                	addi	sp,sp,-48
    80004036:	f406                	sd	ra,40(sp)
    80004038:	f022                	sd	s0,32(sp)
    8000403a:	ec26                	sd	s1,24(sp)
    8000403c:	e84a                	sd	s2,16(sp)
    8000403e:	e44e                	sd	s3,8(sp)
    80004040:	1800                	addi	s0,sp,48
    80004042:	892a                	mv	s2,a0
    80004044:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004046:	0001d497          	auipc	s1,0x1d
    8000404a:	aba48493          	addi	s1,s1,-1350 # 80020b00 <log>
    8000404e:	00004597          	auipc	a1,0x4
    80004052:	4c258593          	addi	a1,a1,1218 # 80008510 <etext+0x510>
    80004056:	8526                	mv	a0,s1
    80004058:	ffffd097          	auipc	ra,0xffffd
    8000405c:	b52080e7          	jalr	-1198(ra) # 80000baa <initlock>
  log.start = sb->logstart;
    80004060:	0149a583          	lw	a1,20(s3)
    80004064:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    80004066:	0109a783          	lw	a5,16(s3)
    8000406a:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    8000406c:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    80004070:	854a                	mv	a0,s2
    80004072:	fffff097          	auipc	ra,0xfffff
    80004076:	e62080e7          	jalr	-414(ra) # 80002ed4 <bread>
  log.lh.n = lh->n;
    8000407a:	4d30                	lw	a2,88(a0)
    8000407c:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    8000407e:	00c05f63          	blez	a2,8000409c <initlog+0x68>
    80004082:	87aa                	mv	a5,a0
    80004084:	0001d717          	auipc	a4,0x1d
    80004088:	aac70713          	addi	a4,a4,-1364 # 80020b30 <log+0x30>
    8000408c:	060a                	slli	a2,a2,0x2
    8000408e:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004090:	4ff4                	lw	a3,92(a5)
    80004092:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004094:	0791                	addi	a5,a5,4
    80004096:	0711                	addi	a4,a4,4
    80004098:	fec79ce3          	bne	a5,a2,80004090 <initlog+0x5c>
  brelse(buf);
    8000409c:	fffff097          	auipc	ra,0xfffff
    800040a0:	f68080e7          	jalr	-152(ra) # 80003004 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800040a4:	4505                	li	a0,1
    800040a6:	00000097          	auipc	ra,0x0
    800040aa:	ec4080e7          	jalr	-316(ra) # 80003f6a <install_trans>
  log.lh.n = 0;
    800040ae:	0001d797          	auipc	a5,0x1d
    800040b2:	a607af23          	sw	zero,-1410(a5) # 80020b2c <log+0x2c>
  write_head(); // clear the log
    800040b6:	00000097          	auipc	ra,0x0
    800040ba:	e4a080e7          	jalr	-438(ra) # 80003f00 <write_head>
}
    800040be:	70a2                	ld	ra,40(sp)
    800040c0:	7402                	ld	s0,32(sp)
    800040c2:	64e2                	ld	s1,24(sp)
    800040c4:	6942                	ld	s2,16(sp)
    800040c6:	69a2                	ld	s3,8(sp)
    800040c8:	6145                	addi	sp,sp,48
    800040ca:	8082                	ret

00000000800040cc <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800040cc:	1101                	addi	sp,sp,-32
    800040ce:	ec06                	sd	ra,24(sp)
    800040d0:	e822                	sd	s0,16(sp)
    800040d2:	e426                	sd	s1,8(sp)
    800040d4:	e04a                	sd	s2,0(sp)
    800040d6:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800040d8:	0001d517          	auipc	a0,0x1d
    800040dc:	a2850513          	addi	a0,a0,-1496 # 80020b00 <log>
    800040e0:	ffffd097          	auipc	ra,0xffffd
    800040e4:	b5e080e7          	jalr	-1186(ra) # 80000c3e <acquire>
  while(1){
    if(log.committing){
    800040e8:	0001d497          	auipc	s1,0x1d
    800040ec:	a1848493          	addi	s1,s1,-1512 # 80020b00 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800040f0:	4979                	li	s2,30
    800040f2:	a039                	j	80004100 <begin_op+0x34>
      sleep(&log, &log.lock);
    800040f4:	85a6                	mv	a1,s1
    800040f6:	8526                	mv	a0,s1
    800040f8:	ffffe097          	auipc	ra,0xffffe
    800040fc:	01a080e7          	jalr	26(ra) # 80002112 <sleep>
    if(log.committing){
    80004100:	50dc                	lw	a5,36(s1)
    80004102:	fbed                	bnez	a5,800040f4 <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80004104:	5098                	lw	a4,32(s1)
    80004106:	2705                	addiw	a4,a4,1
    80004108:	0027179b          	slliw	a5,a4,0x2
    8000410c:	9fb9                	addw	a5,a5,a4
    8000410e:	0017979b          	slliw	a5,a5,0x1
    80004112:	54d4                	lw	a3,44(s1)
    80004114:	9fb5                	addw	a5,a5,a3
    80004116:	00f95963          	bge	s2,a5,80004128 <begin_op+0x5c>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    8000411a:	85a6                	mv	a1,s1
    8000411c:	8526                	mv	a0,s1
    8000411e:	ffffe097          	auipc	ra,0xffffe
    80004122:	ff4080e7          	jalr	-12(ra) # 80002112 <sleep>
    80004126:	bfe9                	j	80004100 <begin_op+0x34>
    } else {
      log.outstanding += 1;
    80004128:	0001d517          	auipc	a0,0x1d
    8000412c:	9d850513          	addi	a0,a0,-1576 # 80020b00 <log>
    80004130:	d118                	sw	a4,32(a0)
      release(&log.lock);
    80004132:	ffffd097          	auipc	ra,0xffffd
    80004136:	bbc080e7          	jalr	-1092(ra) # 80000cee <release>
      break;
    }
  }
}
    8000413a:	60e2                	ld	ra,24(sp)
    8000413c:	6442                	ld	s0,16(sp)
    8000413e:	64a2                	ld	s1,8(sp)
    80004140:	6902                	ld	s2,0(sp)
    80004142:	6105                	addi	sp,sp,32
    80004144:	8082                	ret

0000000080004146 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004146:	7139                	addi	sp,sp,-64
    80004148:	fc06                	sd	ra,56(sp)
    8000414a:	f822                	sd	s0,48(sp)
    8000414c:	f426                	sd	s1,40(sp)
    8000414e:	f04a                	sd	s2,32(sp)
    80004150:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004152:	0001d497          	auipc	s1,0x1d
    80004156:	9ae48493          	addi	s1,s1,-1618 # 80020b00 <log>
    8000415a:	8526                	mv	a0,s1
    8000415c:	ffffd097          	auipc	ra,0xffffd
    80004160:	ae2080e7          	jalr	-1310(ra) # 80000c3e <acquire>
  log.outstanding -= 1;
    80004164:	509c                	lw	a5,32(s1)
    80004166:	37fd                	addiw	a5,a5,-1
    80004168:	893e                	mv	s2,a5
    8000416a:	d09c                	sw	a5,32(s1)
  if(log.committing)
    8000416c:	50dc                	lw	a5,36(s1)
    8000416e:	e7b9                	bnez	a5,800041bc <end_op+0x76>
    panic("log.committing");
  if(log.outstanding == 0){
    80004170:	06091263          	bnez	s2,800041d4 <end_op+0x8e>
    do_commit = 1;
    log.committing = 1;
    80004174:	0001d497          	auipc	s1,0x1d
    80004178:	98c48493          	addi	s1,s1,-1652 # 80020b00 <log>
    8000417c:	4785                	li	a5,1
    8000417e:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004180:	8526                	mv	a0,s1
    80004182:	ffffd097          	auipc	ra,0xffffd
    80004186:	b6c080e7          	jalr	-1172(ra) # 80000cee <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    8000418a:	54dc                	lw	a5,44(s1)
    8000418c:	06f04863          	bgtz	a5,800041fc <end_op+0xb6>
    acquire(&log.lock);
    80004190:	0001d497          	auipc	s1,0x1d
    80004194:	97048493          	addi	s1,s1,-1680 # 80020b00 <log>
    80004198:	8526                	mv	a0,s1
    8000419a:	ffffd097          	auipc	ra,0xffffd
    8000419e:	aa4080e7          	jalr	-1372(ra) # 80000c3e <acquire>
    log.committing = 0;
    800041a2:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    800041a6:	8526                	mv	a0,s1
    800041a8:	ffffe097          	auipc	ra,0xffffe
    800041ac:	fce080e7          	jalr	-50(ra) # 80002176 <wakeup>
    release(&log.lock);
    800041b0:	8526                	mv	a0,s1
    800041b2:	ffffd097          	auipc	ra,0xffffd
    800041b6:	b3c080e7          	jalr	-1220(ra) # 80000cee <release>
}
    800041ba:	a81d                	j	800041f0 <end_op+0xaa>
    800041bc:	ec4e                	sd	s3,24(sp)
    800041be:	e852                	sd	s4,16(sp)
    800041c0:	e456                	sd	s5,8(sp)
    800041c2:	e05a                	sd	s6,0(sp)
    panic("log.committing");
    800041c4:	00004517          	auipc	a0,0x4
    800041c8:	35450513          	addi	a0,a0,852 # 80008518 <etext+0x518>
    800041cc:	ffffc097          	auipc	ra,0xffffc
    800041d0:	394080e7          	jalr	916(ra) # 80000560 <panic>
    wakeup(&log);
    800041d4:	0001d497          	auipc	s1,0x1d
    800041d8:	92c48493          	addi	s1,s1,-1748 # 80020b00 <log>
    800041dc:	8526                	mv	a0,s1
    800041de:	ffffe097          	auipc	ra,0xffffe
    800041e2:	f98080e7          	jalr	-104(ra) # 80002176 <wakeup>
  release(&log.lock);
    800041e6:	8526                	mv	a0,s1
    800041e8:	ffffd097          	auipc	ra,0xffffd
    800041ec:	b06080e7          	jalr	-1274(ra) # 80000cee <release>
}
    800041f0:	70e2                	ld	ra,56(sp)
    800041f2:	7442                	ld	s0,48(sp)
    800041f4:	74a2                	ld	s1,40(sp)
    800041f6:	7902                	ld	s2,32(sp)
    800041f8:	6121                	addi	sp,sp,64
    800041fa:	8082                	ret
    800041fc:	ec4e                	sd	s3,24(sp)
    800041fe:	e852                	sd	s4,16(sp)
    80004200:	e456                	sd	s5,8(sp)
    80004202:	e05a                	sd	s6,0(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004204:	0001da97          	auipc	s5,0x1d
    80004208:	92ca8a93          	addi	s5,s5,-1748 # 80020b30 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    8000420c:	0001da17          	auipc	s4,0x1d
    80004210:	8f4a0a13          	addi	s4,s4,-1804 # 80020b00 <log>
    memmove(to->data, from->data, BSIZE);
    80004214:	40000b13          	li	s6,1024
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80004218:	018a2583          	lw	a1,24(s4)
    8000421c:	012585bb          	addw	a1,a1,s2
    80004220:	2585                	addiw	a1,a1,1
    80004222:	028a2503          	lw	a0,40(s4)
    80004226:	fffff097          	auipc	ra,0xfffff
    8000422a:	cae080e7          	jalr	-850(ra) # 80002ed4 <bread>
    8000422e:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004230:	000aa583          	lw	a1,0(s5)
    80004234:	028a2503          	lw	a0,40(s4)
    80004238:	fffff097          	auipc	ra,0xfffff
    8000423c:	c9c080e7          	jalr	-868(ra) # 80002ed4 <bread>
    80004240:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004242:	865a                	mv	a2,s6
    80004244:	05850593          	addi	a1,a0,88
    80004248:	05848513          	addi	a0,s1,88
    8000424c:	ffffd097          	auipc	ra,0xffffd
    80004250:	b4e080e7          	jalr	-1202(ra) # 80000d9a <memmove>
    bwrite(to);  // write the log
    80004254:	8526                	mv	a0,s1
    80004256:	fffff097          	auipc	ra,0xfffff
    8000425a:	d70080e7          	jalr	-656(ra) # 80002fc6 <bwrite>
    brelse(from);
    8000425e:	854e                	mv	a0,s3
    80004260:	fffff097          	auipc	ra,0xfffff
    80004264:	da4080e7          	jalr	-604(ra) # 80003004 <brelse>
    brelse(to);
    80004268:	8526                	mv	a0,s1
    8000426a:	fffff097          	auipc	ra,0xfffff
    8000426e:	d9a080e7          	jalr	-614(ra) # 80003004 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004272:	2905                	addiw	s2,s2,1
    80004274:	0a91                	addi	s5,s5,4
    80004276:	02ca2783          	lw	a5,44(s4)
    8000427a:	f8f94fe3          	blt	s2,a5,80004218 <end_op+0xd2>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    8000427e:	00000097          	auipc	ra,0x0
    80004282:	c82080e7          	jalr	-894(ra) # 80003f00 <write_head>
    install_trans(0); // Now install writes to home locations
    80004286:	4501                	li	a0,0
    80004288:	00000097          	auipc	ra,0x0
    8000428c:	ce2080e7          	jalr	-798(ra) # 80003f6a <install_trans>
    log.lh.n = 0;
    80004290:	0001d797          	auipc	a5,0x1d
    80004294:	8807ae23          	sw	zero,-1892(a5) # 80020b2c <log+0x2c>
    write_head();    // Erase the transaction from the log
    80004298:	00000097          	auipc	ra,0x0
    8000429c:	c68080e7          	jalr	-920(ra) # 80003f00 <write_head>
    800042a0:	69e2                	ld	s3,24(sp)
    800042a2:	6a42                	ld	s4,16(sp)
    800042a4:	6aa2                	ld	s5,8(sp)
    800042a6:	6b02                	ld	s6,0(sp)
    800042a8:	b5e5                	j	80004190 <end_op+0x4a>

00000000800042aa <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800042aa:	1101                	addi	sp,sp,-32
    800042ac:	ec06                	sd	ra,24(sp)
    800042ae:	e822                	sd	s0,16(sp)
    800042b0:	e426                	sd	s1,8(sp)
    800042b2:	e04a                	sd	s2,0(sp)
    800042b4:	1000                	addi	s0,sp,32
    800042b6:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    800042b8:	0001d917          	auipc	s2,0x1d
    800042bc:	84890913          	addi	s2,s2,-1976 # 80020b00 <log>
    800042c0:	854a                	mv	a0,s2
    800042c2:	ffffd097          	auipc	ra,0xffffd
    800042c6:	97c080e7          	jalr	-1668(ra) # 80000c3e <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    800042ca:	02c92603          	lw	a2,44(s2)
    800042ce:	47f5                	li	a5,29
    800042d0:	06c7c563          	blt	a5,a2,8000433a <log_write+0x90>
    800042d4:	0001d797          	auipc	a5,0x1d
    800042d8:	8487a783          	lw	a5,-1976(a5) # 80020b1c <log+0x1c>
    800042dc:	37fd                	addiw	a5,a5,-1
    800042de:	04f65e63          	bge	a2,a5,8000433a <log_write+0x90>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800042e2:	0001d797          	auipc	a5,0x1d
    800042e6:	83e7a783          	lw	a5,-1986(a5) # 80020b20 <log+0x20>
    800042ea:	06f05063          	blez	a5,8000434a <log_write+0xa0>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800042ee:	4781                	li	a5,0
    800042f0:	06c05563          	blez	a2,8000435a <log_write+0xb0>
    if (log.lh.block[i] == b->blockno)   // log absorption
    800042f4:	44cc                	lw	a1,12(s1)
    800042f6:	0001d717          	auipc	a4,0x1d
    800042fa:	83a70713          	addi	a4,a4,-1990 # 80020b30 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800042fe:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004300:	4314                	lw	a3,0(a4)
    80004302:	04b68c63          	beq	a3,a1,8000435a <log_write+0xb0>
  for (i = 0; i < log.lh.n; i++) {
    80004306:	2785                	addiw	a5,a5,1
    80004308:	0711                	addi	a4,a4,4
    8000430a:	fef61be3          	bne	a2,a5,80004300 <log_write+0x56>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000430e:	0621                	addi	a2,a2,8
    80004310:	060a                	slli	a2,a2,0x2
    80004312:	0001c797          	auipc	a5,0x1c
    80004316:	7ee78793          	addi	a5,a5,2030 # 80020b00 <log>
    8000431a:	97b2                	add	a5,a5,a2
    8000431c:	44d8                	lw	a4,12(s1)
    8000431e:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80004320:	8526                	mv	a0,s1
    80004322:	fffff097          	auipc	ra,0xfffff
    80004326:	d7a080e7          	jalr	-646(ra) # 8000309c <bpin>
    log.lh.n++;
    8000432a:	0001c717          	auipc	a4,0x1c
    8000432e:	7d670713          	addi	a4,a4,2006 # 80020b00 <log>
    80004332:	575c                	lw	a5,44(a4)
    80004334:	2785                	addiw	a5,a5,1
    80004336:	d75c                	sw	a5,44(a4)
    80004338:	a82d                	j	80004372 <log_write+0xc8>
    panic("too big a transaction");
    8000433a:	00004517          	auipc	a0,0x4
    8000433e:	1ee50513          	addi	a0,a0,494 # 80008528 <etext+0x528>
    80004342:	ffffc097          	auipc	ra,0xffffc
    80004346:	21e080e7          	jalr	542(ra) # 80000560 <panic>
    panic("log_write outside of trans");
    8000434a:	00004517          	auipc	a0,0x4
    8000434e:	1f650513          	addi	a0,a0,502 # 80008540 <etext+0x540>
    80004352:	ffffc097          	auipc	ra,0xffffc
    80004356:	20e080e7          	jalr	526(ra) # 80000560 <panic>
  log.lh.block[i] = b->blockno;
    8000435a:	00878693          	addi	a3,a5,8
    8000435e:	068a                	slli	a3,a3,0x2
    80004360:	0001c717          	auipc	a4,0x1c
    80004364:	7a070713          	addi	a4,a4,1952 # 80020b00 <log>
    80004368:	9736                	add	a4,a4,a3
    8000436a:	44d4                	lw	a3,12(s1)
    8000436c:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    8000436e:	faf609e3          	beq	a2,a5,80004320 <log_write+0x76>
  }
  release(&log.lock);
    80004372:	0001c517          	auipc	a0,0x1c
    80004376:	78e50513          	addi	a0,a0,1934 # 80020b00 <log>
    8000437a:	ffffd097          	auipc	ra,0xffffd
    8000437e:	974080e7          	jalr	-1676(ra) # 80000cee <release>
}
    80004382:	60e2                	ld	ra,24(sp)
    80004384:	6442                	ld	s0,16(sp)
    80004386:	64a2                	ld	s1,8(sp)
    80004388:	6902                	ld	s2,0(sp)
    8000438a:	6105                	addi	sp,sp,32
    8000438c:	8082                	ret

000000008000438e <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000438e:	1101                	addi	sp,sp,-32
    80004390:	ec06                	sd	ra,24(sp)
    80004392:	e822                	sd	s0,16(sp)
    80004394:	e426                	sd	s1,8(sp)
    80004396:	e04a                	sd	s2,0(sp)
    80004398:	1000                	addi	s0,sp,32
    8000439a:	84aa                	mv	s1,a0
    8000439c:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000439e:	00004597          	auipc	a1,0x4
    800043a2:	1c258593          	addi	a1,a1,450 # 80008560 <etext+0x560>
    800043a6:	0521                	addi	a0,a0,8
    800043a8:	ffffd097          	auipc	ra,0xffffd
    800043ac:	802080e7          	jalr	-2046(ra) # 80000baa <initlock>
  lk->name = name;
    800043b0:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800043b4:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800043b8:	0204a423          	sw	zero,40(s1)
}
    800043bc:	60e2                	ld	ra,24(sp)
    800043be:	6442                	ld	s0,16(sp)
    800043c0:	64a2                	ld	s1,8(sp)
    800043c2:	6902                	ld	s2,0(sp)
    800043c4:	6105                	addi	sp,sp,32
    800043c6:	8082                	ret

00000000800043c8 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    800043c8:	1101                	addi	sp,sp,-32
    800043ca:	ec06                	sd	ra,24(sp)
    800043cc:	e822                	sd	s0,16(sp)
    800043ce:	e426                	sd	s1,8(sp)
    800043d0:	e04a                	sd	s2,0(sp)
    800043d2:	1000                	addi	s0,sp,32
    800043d4:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800043d6:	00850913          	addi	s2,a0,8
    800043da:	854a                	mv	a0,s2
    800043dc:	ffffd097          	auipc	ra,0xffffd
    800043e0:	862080e7          	jalr	-1950(ra) # 80000c3e <acquire>
  while (lk->locked) {
    800043e4:	409c                	lw	a5,0(s1)
    800043e6:	cb89                	beqz	a5,800043f8 <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    800043e8:	85ca                	mv	a1,s2
    800043ea:	8526                	mv	a0,s1
    800043ec:	ffffe097          	auipc	ra,0xffffe
    800043f0:	d26080e7          	jalr	-730(ra) # 80002112 <sleep>
  while (lk->locked) {
    800043f4:	409c                	lw	a5,0(s1)
    800043f6:	fbed                	bnez	a5,800043e8 <acquiresleep+0x20>
  }
  lk->locked = 1;
    800043f8:	4785                	li	a5,1
    800043fa:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800043fc:	ffffd097          	auipc	ra,0xffffd
    80004400:	66c080e7          	jalr	1644(ra) # 80001a68 <myproc>
    80004404:	591c                	lw	a5,48(a0)
    80004406:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004408:	854a                	mv	a0,s2
    8000440a:	ffffd097          	auipc	ra,0xffffd
    8000440e:	8e4080e7          	jalr	-1820(ra) # 80000cee <release>
}
    80004412:	60e2                	ld	ra,24(sp)
    80004414:	6442                	ld	s0,16(sp)
    80004416:	64a2                	ld	s1,8(sp)
    80004418:	6902                	ld	s2,0(sp)
    8000441a:	6105                	addi	sp,sp,32
    8000441c:	8082                	ret

000000008000441e <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000441e:	1101                	addi	sp,sp,-32
    80004420:	ec06                	sd	ra,24(sp)
    80004422:	e822                	sd	s0,16(sp)
    80004424:	e426                	sd	s1,8(sp)
    80004426:	e04a                	sd	s2,0(sp)
    80004428:	1000                	addi	s0,sp,32
    8000442a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000442c:	00850913          	addi	s2,a0,8
    80004430:	854a                	mv	a0,s2
    80004432:	ffffd097          	auipc	ra,0xffffd
    80004436:	80c080e7          	jalr	-2036(ra) # 80000c3e <acquire>
  lk->locked = 0;
    8000443a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000443e:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004442:	8526                	mv	a0,s1
    80004444:	ffffe097          	auipc	ra,0xffffe
    80004448:	d32080e7          	jalr	-718(ra) # 80002176 <wakeup>
  release(&lk->lk);
    8000444c:	854a                	mv	a0,s2
    8000444e:	ffffd097          	auipc	ra,0xffffd
    80004452:	8a0080e7          	jalr	-1888(ra) # 80000cee <release>
}
    80004456:	60e2                	ld	ra,24(sp)
    80004458:	6442                	ld	s0,16(sp)
    8000445a:	64a2                	ld	s1,8(sp)
    8000445c:	6902                	ld	s2,0(sp)
    8000445e:	6105                	addi	sp,sp,32
    80004460:	8082                	ret

0000000080004462 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004462:	7179                	addi	sp,sp,-48
    80004464:	f406                	sd	ra,40(sp)
    80004466:	f022                	sd	s0,32(sp)
    80004468:	ec26                	sd	s1,24(sp)
    8000446a:	e84a                	sd	s2,16(sp)
    8000446c:	1800                	addi	s0,sp,48
    8000446e:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80004470:	00850913          	addi	s2,a0,8
    80004474:	854a                	mv	a0,s2
    80004476:	ffffc097          	auipc	ra,0xffffc
    8000447a:	7c8080e7          	jalr	1992(ra) # 80000c3e <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    8000447e:	409c                	lw	a5,0(s1)
    80004480:	ef91                	bnez	a5,8000449c <holdingsleep+0x3a>
    80004482:	4481                	li	s1,0
  release(&lk->lk);
    80004484:	854a                	mv	a0,s2
    80004486:	ffffd097          	auipc	ra,0xffffd
    8000448a:	868080e7          	jalr	-1944(ra) # 80000cee <release>
  return r;
}
    8000448e:	8526                	mv	a0,s1
    80004490:	70a2                	ld	ra,40(sp)
    80004492:	7402                	ld	s0,32(sp)
    80004494:	64e2                	ld	s1,24(sp)
    80004496:	6942                	ld	s2,16(sp)
    80004498:	6145                	addi	sp,sp,48
    8000449a:	8082                	ret
    8000449c:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000449e:	0284a983          	lw	s3,40(s1)
    800044a2:	ffffd097          	auipc	ra,0xffffd
    800044a6:	5c6080e7          	jalr	1478(ra) # 80001a68 <myproc>
    800044aa:	5904                	lw	s1,48(a0)
    800044ac:	413484b3          	sub	s1,s1,s3
    800044b0:	0014b493          	seqz	s1,s1
    800044b4:	69a2                	ld	s3,8(sp)
    800044b6:	b7f9                	j	80004484 <holdingsleep+0x22>

00000000800044b8 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800044b8:	1141                	addi	sp,sp,-16
    800044ba:	e406                	sd	ra,8(sp)
    800044bc:	e022                	sd	s0,0(sp)
    800044be:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800044c0:	00004597          	auipc	a1,0x4
    800044c4:	0b058593          	addi	a1,a1,176 # 80008570 <etext+0x570>
    800044c8:	0001c517          	auipc	a0,0x1c
    800044cc:	78050513          	addi	a0,a0,1920 # 80020c48 <ftable>
    800044d0:	ffffc097          	auipc	ra,0xffffc
    800044d4:	6da080e7          	jalr	1754(ra) # 80000baa <initlock>
}
    800044d8:	60a2                	ld	ra,8(sp)
    800044da:	6402                	ld	s0,0(sp)
    800044dc:	0141                	addi	sp,sp,16
    800044de:	8082                	ret

00000000800044e0 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    800044e0:	1101                	addi	sp,sp,-32
    800044e2:	ec06                	sd	ra,24(sp)
    800044e4:	e822                	sd	s0,16(sp)
    800044e6:	e426                	sd	s1,8(sp)
    800044e8:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800044ea:	0001c517          	auipc	a0,0x1c
    800044ee:	75e50513          	addi	a0,a0,1886 # 80020c48 <ftable>
    800044f2:	ffffc097          	auipc	ra,0xffffc
    800044f6:	74c080e7          	jalr	1868(ra) # 80000c3e <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800044fa:	0001c497          	auipc	s1,0x1c
    800044fe:	76648493          	addi	s1,s1,1894 # 80020c60 <ftable+0x18>
    80004502:	0001d717          	auipc	a4,0x1d
    80004506:	6fe70713          	addi	a4,a4,1790 # 80021c00 <disk>
    if(f->ref == 0){
    8000450a:	40dc                	lw	a5,4(s1)
    8000450c:	cf99                	beqz	a5,8000452a <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000450e:	02848493          	addi	s1,s1,40
    80004512:	fee49ce3          	bne	s1,a4,8000450a <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004516:	0001c517          	auipc	a0,0x1c
    8000451a:	73250513          	addi	a0,a0,1842 # 80020c48 <ftable>
    8000451e:	ffffc097          	auipc	ra,0xffffc
    80004522:	7d0080e7          	jalr	2000(ra) # 80000cee <release>
  return 0;
    80004526:	4481                	li	s1,0
    80004528:	a819                	j	8000453e <filealloc+0x5e>
      f->ref = 1;
    8000452a:	4785                	li	a5,1
    8000452c:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000452e:	0001c517          	auipc	a0,0x1c
    80004532:	71a50513          	addi	a0,a0,1818 # 80020c48 <ftable>
    80004536:	ffffc097          	auipc	ra,0xffffc
    8000453a:	7b8080e7          	jalr	1976(ra) # 80000cee <release>
}
    8000453e:	8526                	mv	a0,s1
    80004540:	60e2                	ld	ra,24(sp)
    80004542:	6442                	ld	s0,16(sp)
    80004544:	64a2                	ld	s1,8(sp)
    80004546:	6105                	addi	sp,sp,32
    80004548:	8082                	ret

000000008000454a <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    8000454a:	1101                	addi	sp,sp,-32
    8000454c:	ec06                	sd	ra,24(sp)
    8000454e:	e822                	sd	s0,16(sp)
    80004550:	e426                	sd	s1,8(sp)
    80004552:	1000                	addi	s0,sp,32
    80004554:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004556:	0001c517          	auipc	a0,0x1c
    8000455a:	6f250513          	addi	a0,a0,1778 # 80020c48 <ftable>
    8000455e:	ffffc097          	auipc	ra,0xffffc
    80004562:	6e0080e7          	jalr	1760(ra) # 80000c3e <acquire>
  if(f->ref < 1)
    80004566:	40dc                	lw	a5,4(s1)
    80004568:	02f05263          	blez	a5,8000458c <filedup+0x42>
    panic("filedup");
  f->ref++;
    8000456c:	2785                	addiw	a5,a5,1
    8000456e:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004570:	0001c517          	auipc	a0,0x1c
    80004574:	6d850513          	addi	a0,a0,1752 # 80020c48 <ftable>
    80004578:	ffffc097          	auipc	ra,0xffffc
    8000457c:	776080e7          	jalr	1910(ra) # 80000cee <release>
  return f;
}
    80004580:	8526                	mv	a0,s1
    80004582:	60e2                	ld	ra,24(sp)
    80004584:	6442                	ld	s0,16(sp)
    80004586:	64a2                	ld	s1,8(sp)
    80004588:	6105                	addi	sp,sp,32
    8000458a:	8082                	ret
    panic("filedup");
    8000458c:	00004517          	auipc	a0,0x4
    80004590:	fec50513          	addi	a0,a0,-20 # 80008578 <etext+0x578>
    80004594:	ffffc097          	auipc	ra,0xffffc
    80004598:	fcc080e7          	jalr	-52(ra) # 80000560 <panic>

000000008000459c <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000459c:	7139                	addi	sp,sp,-64
    8000459e:	fc06                	sd	ra,56(sp)
    800045a0:	f822                	sd	s0,48(sp)
    800045a2:	f426                	sd	s1,40(sp)
    800045a4:	0080                	addi	s0,sp,64
    800045a6:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800045a8:	0001c517          	auipc	a0,0x1c
    800045ac:	6a050513          	addi	a0,a0,1696 # 80020c48 <ftable>
    800045b0:	ffffc097          	auipc	ra,0xffffc
    800045b4:	68e080e7          	jalr	1678(ra) # 80000c3e <acquire>
  if(f->ref < 1)
    800045b8:	40dc                	lw	a5,4(s1)
    800045ba:	04f05a63          	blez	a5,8000460e <fileclose+0x72>
    panic("fileclose");
  if(--f->ref > 0){
    800045be:	37fd                	addiw	a5,a5,-1
    800045c0:	c0dc                	sw	a5,4(s1)
    800045c2:	06f04263          	bgtz	a5,80004626 <fileclose+0x8a>
    800045c6:	f04a                	sd	s2,32(sp)
    800045c8:	ec4e                	sd	s3,24(sp)
    800045ca:	e852                	sd	s4,16(sp)
    800045cc:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800045ce:	0004a903          	lw	s2,0(s1)
    800045d2:	0094ca83          	lbu	s5,9(s1)
    800045d6:	0104ba03          	ld	s4,16(s1)
    800045da:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    800045de:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800045e2:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800045e6:	0001c517          	auipc	a0,0x1c
    800045ea:	66250513          	addi	a0,a0,1634 # 80020c48 <ftable>
    800045ee:	ffffc097          	auipc	ra,0xffffc
    800045f2:	700080e7          	jalr	1792(ra) # 80000cee <release>

  if(ff.type == FD_PIPE){
    800045f6:	4785                	li	a5,1
    800045f8:	04f90463          	beq	s2,a5,80004640 <fileclose+0xa4>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    800045fc:	3979                	addiw	s2,s2,-2
    800045fe:	4785                	li	a5,1
    80004600:	0527fb63          	bgeu	a5,s2,80004656 <fileclose+0xba>
    80004604:	7902                	ld	s2,32(sp)
    80004606:	69e2                	ld	s3,24(sp)
    80004608:	6a42                	ld	s4,16(sp)
    8000460a:	6aa2                	ld	s5,8(sp)
    8000460c:	a02d                	j	80004636 <fileclose+0x9a>
    8000460e:	f04a                	sd	s2,32(sp)
    80004610:	ec4e                	sd	s3,24(sp)
    80004612:	e852                	sd	s4,16(sp)
    80004614:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004616:	00004517          	auipc	a0,0x4
    8000461a:	f6a50513          	addi	a0,a0,-150 # 80008580 <etext+0x580>
    8000461e:	ffffc097          	auipc	ra,0xffffc
    80004622:	f42080e7          	jalr	-190(ra) # 80000560 <panic>
    release(&ftable.lock);
    80004626:	0001c517          	auipc	a0,0x1c
    8000462a:	62250513          	addi	a0,a0,1570 # 80020c48 <ftable>
    8000462e:	ffffc097          	auipc	ra,0xffffc
    80004632:	6c0080e7          	jalr	1728(ra) # 80000cee <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004636:	70e2                	ld	ra,56(sp)
    80004638:	7442                	ld	s0,48(sp)
    8000463a:	74a2                	ld	s1,40(sp)
    8000463c:	6121                	addi	sp,sp,64
    8000463e:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004640:	85d6                	mv	a1,s5
    80004642:	8552                	mv	a0,s4
    80004644:	00000097          	auipc	ra,0x0
    80004648:	3ac080e7          	jalr	940(ra) # 800049f0 <pipeclose>
    8000464c:	7902                	ld	s2,32(sp)
    8000464e:	69e2                	ld	s3,24(sp)
    80004650:	6a42                	ld	s4,16(sp)
    80004652:	6aa2                	ld	s5,8(sp)
    80004654:	b7cd                	j	80004636 <fileclose+0x9a>
    begin_op();
    80004656:	00000097          	auipc	ra,0x0
    8000465a:	a76080e7          	jalr	-1418(ra) # 800040cc <begin_op>
    iput(ff.ip);
    8000465e:	854e                	mv	a0,s3
    80004660:	fffff097          	auipc	ra,0xfffff
    80004664:	240080e7          	jalr	576(ra) # 800038a0 <iput>
    end_op();
    80004668:	00000097          	auipc	ra,0x0
    8000466c:	ade080e7          	jalr	-1314(ra) # 80004146 <end_op>
    80004670:	7902                	ld	s2,32(sp)
    80004672:	69e2                	ld	s3,24(sp)
    80004674:	6a42                	ld	s4,16(sp)
    80004676:	6aa2                	ld	s5,8(sp)
    80004678:	bf7d                	j	80004636 <fileclose+0x9a>

000000008000467a <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000467a:	715d                	addi	sp,sp,-80
    8000467c:	e486                	sd	ra,72(sp)
    8000467e:	e0a2                	sd	s0,64(sp)
    80004680:	fc26                	sd	s1,56(sp)
    80004682:	f44e                	sd	s3,40(sp)
    80004684:	0880                	addi	s0,sp,80
    80004686:	84aa                	mv	s1,a0
    80004688:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    8000468a:	ffffd097          	auipc	ra,0xffffd
    8000468e:	3de080e7          	jalr	990(ra) # 80001a68 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004692:	409c                	lw	a5,0(s1)
    80004694:	37f9                	addiw	a5,a5,-2
    80004696:	4705                	li	a4,1
    80004698:	04f76a63          	bltu	a4,a5,800046ec <filestat+0x72>
    8000469c:	f84a                	sd	s2,48(sp)
    8000469e:	f052                	sd	s4,32(sp)
    800046a0:	892a                	mv	s2,a0
    ilock(f->ip);
    800046a2:	6c88                	ld	a0,24(s1)
    800046a4:	fffff097          	auipc	ra,0xfffff
    800046a8:	03e080e7          	jalr	62(ra) # 800036e2 <ilock>
    stati(f->ip, &st);
    800046ac:	fb840a13          	addi	s4,s0,-72
    800046b0:	85d2                	mv	a1,s4
    800046b2:	6c88                	ld	a0,24(s1)
    800046b4:	fffff097          	auipc	ra,0xfffff
    800046b8:	2bc080e7          	jalr	700(ra) # 80003970 <stati>
    iunlock(f->ip);
    800046bc:	6c88                	ld	a0,24(s1)
    800046be:	fffff097          	auipc	ra,0xfffff
    800046c2:	0ea080e7          	jalr	234(ra) # 800037a8 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800046c6:	46e1                	li	a3,24
    800046c8:	8652                	mv	a2,s4
    800046ca:	85ce                	mv	a1,s3
    800046cc:	05093503          	ld	a0,80(s2)
    800046d0:	ffffd097          	auipc	ra,0xffffd
    800046d4:	040080e7          	jalr	64(ra) # 80001710 <copyout>
    800046d8:	41f5551b          	sraiw	a0,a0,0x1f
    800046dc:	7942                	ld	s2,48(sp)
    800046de:	7a02                	ld	s4,32(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800046e0:	60a6                	ld	ra,72(sp)
    800046e2:	6406                	ld	s0,64(sp)
    800046e4:	74e2                	ld	s1,56(sp)
    800046e6:	79a2                	ld	s3,40(sp)
    800046e8:	6161                	addi	sp,sp,80
    800046ea:	8082                	ret
  return -1;
    800046ec:	557d                	li	a0,-1
    800046ee:	bfcd                	j	800046e0 <filestat+0x66>

00000000800046f0 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800046f0:	7179                	addi	sp,sp,-48
    800046f2:	f406                	sd	ra,40(sp)
    800046f4:	f022                	sd	s0,32(sp)
    800046f6:	e84a                	sd	s2,16(sp)
    800046f8:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800046fa:	00854783          	lbu	a5,8(a0)
    800046fe:	cbc5                	beqz	a5,800047ae <fileread+0xbe>
    80004700:	ec26                	sd	s1,24(sp)
    80004702:	e44e                	sd	s3,8(sp)
    80004704:	84aa                	mv	s1,a0
    80004706:	89ae                	mv	s3,a1
    80004708:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    8000470a:	411c                	lw	a5,0(a0)
    8000470c:	4705                	li	a4,1
    8000470e:	04e78963          	beq	a5,a4,80004760 <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004712:	470d                	li	a4,3
    80004714:	04e78f63          	beq	a5,a4,80004772 <fileread+0x82>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80004718:	4709                	li	a4,2
    8000471a:	08e79263          	bne	a5,a4,8000479e <fileread+0xae>
    ilock(f->ip);
    8000471e:	6d08                	ld	a0,24(a0)
    80004720:	fffff097          	auipc	ra,0xfffff
    80004724:	fc2080e7          	jalr	-62(ra) # 800036e2 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004728:	874a                	mv	a4,s2
    8000472a:	5094                	lw	a3,32(s1)
    8000472c:	864e                	mv	a2,s3
    8000472e:	4585                	li	a1,1
    80004730:	6c88                	ld	a0,24(s1)
    80004732:	fffff097          	auipc	ra,0xfffff
    80004736:	26c080e7          	jalr	620(ra) # 8000399e <readi>
    8000473a:	892a                	mv	s2,a0
    8000473c:	00a05563          	blez	a0,80004746 <fileread+0x56>
      f->off += r;
    80004740:	509c                	lw	a5,32(s1)
    80004742:	9fa9                	addw	a5,a5,a0
    80004744:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004746:	6c88                	ld	a0,24(s1)
    80004748:	fffff097          	auipc	ra,0xfffff
    8000474c:	060080e7          	jalr	96(ra) # 800037a8 <iunlock>
    80004750:	64e2                	ld	s1,24(sp)
    80004752:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004754:	854a                	mv	a0,s2
    80004756:	70a2                	ld	ra,40(sp)
    80004758:	7402                	ld	s0,32(sp)
    8000475a:	6942                	ld	s2,16(sp)
    8000475c:	6145                	addi	sp,sp,48
    8000475e:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004760:	6908                	ld	a0,16(a0)
    80004762:	00000097          	auipc	ra,0x0
    80004766:	41a080e7          	jalr	1050(ra) # 80004b7c <piperead>
    8000476a:	892a                	mv	s2,a0
    8000476c:	64e2                	ld	s1,24(sp)
    8000476e:	69a2                	ld	s3,8(sp)
    80004770:	b7d5                	j	80004754 <fileread+0x64>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004772:	02451783          	lh	a5,36(a0)
    80004776:	03079693          	slli	a3,a5,0x30
    8000477a:	92c1                	srli	a3,a3,0x30
    8000477c:	4725                	li	a4,9
    8000477e:	02d76a63          	bltu	a4,a3,800047b2 <fileread+0xc2>
    80004782:	0792                	slli	a5,a5,0x4
    80004784:	0001c717          	auipc	a4,0x1c
    80004788:	42470713          	addi	a4,a4,1060 # 80020ba8 <devsw>
    8000478c:	97ba                	add	a5,a5,a4
    8000478e:	639c                	ld	a5,0(a5)
    80004790:	c78d                	beqz	a5,800047ba <fileread+0xca>
    r = devsw[f->major].read(1, addr, n);
    80004792:	4505                	li	a0,1
    80004794:	9782                	jalr	a5
    80004796:	892a                	mv	s2,a0
    80004798:	64e2                	ld	s1,24(sp)
    8000479a:	69a2                	ld	s3,8(sp)
    8000479c:	bf65                	j	80004754 <fileread+0x64>
    panic("fileread");
    8000479e:	00004517          	auipc	a0,0x4
    800047a2:	df250513          	addi	a0,a0,-526 # 80008590 <etext+0x590>
    800047a6:	ffffc097          	auipc	ra,0xffffc
    800047aa:	dba080e7          	jalr	-582(ra) # 80000560 <panic>
    return -1;
    800047ae:	597d                	li	s2,-1
    800047b0:	b755                	j	80004754 <fileread+0x64>
      return -1;
    800047b2:	597d                	li	s2,-1
    800047b4:	64e2                	ld	s1,24(sp)
    800047b6:	69a2                	ld	s3,8(sp)
    800047b8:	bf71                	j	80004754 <fileread+0x64>
    800047ba:	597d                	li	s2,-1
    800047bc:	64e2                	ld	s1,24(sp)
    800047be:	69a2                	ld	s3,8(sp)
    800047c0:	bf51                	j	80004754 <fileread+0x64>

00000000800047c2 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800047c2:	00954783          	lbu	a5,9(a0)
    800047c6:	12078c63          	beqz	a5,800048fe <filewrite+0x13c>
{
    800047ca:	711d                	addi	sp,sp,-96
    800047cc:	ec86                	sd	ra,88(sp)
    800047ce:	e8a2                	sd	s0,80(sp)
    800047d0:	e0ca                	sd	s2,64(sp)
    800047d2:	f456                	sd	s5,40(sp)
    800047d4:	f05a                	sd	s6,32(sp)
    800047d6:	1080                	addi	s0,sp,96
    800047d8:	892a                	mv	s2,a0
    800047da:	8b2e                	mv	s6,a1
    800047dc:	8ab2                	mv	s5,a2
    return -1;

  if(f->type == FD_PIPE){
    800047de:	411c                	lw	a5,0(a0)
    800047e0:	4705                	li	a4,1
    800047e2:	02e78963          	beq	a5,a4,80004814 <filewrite+0x52>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800047e6:	470d                	li	a4,3
    800047e8:	02e78c63          	beq	a5,a4,80004820 <filewrite+0x5e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    800047ec:	4709                	li	a4,2
    800047ee:	0ee79a63          	bne	a5,a4,800048e2 <filewrite+0x120>
    800047f2:	f852                	sd	s4,48(sp)
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    800047f4:	0cc05563          	blez	a2,800048be <filewrite+0xfc>
    800047f8:	e4a6                	sd	s1,72(sp)
    800047fa:	fc4e                	sd	s3,56(sp)
    800047fc:	ec5e                	sd	s7,24(sp)
    800047fe:	e862                	sd	s8,16(sp)
    80004800:	e466                	sd	s9,8(sp)
    int i = 0;
    80004802:	4a01                	li	s4,0
      int n1 = n - i;
      if(n1 > max)
    80004804:	6b85                	lui	s7,0x1
    80004806:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000480a:	6c85                	lui	s9,0x1
    8000480c:	c00c8c9b          	addiw	s9,s9,-1024 # c00 <_entry-0x7ffff400>
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004810:	4c05                	li	s8,1
    80004812:	a849                	j	800048a4 <filewrite+0xe2>
    ret = pipewrite(f->pipe, addr, n);
    80004814:	6908                	ld	a0,16(a0)
    80004816:	00000097          	auipc	ra,0x0
    8000481a:	24a080e7          	jalr	586(ra) # 80004a60 <pipewrite>
    8000481e:	a85d                	j	800048d4 <filewrite+0x112>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004820:	02451783          	lh	a5,36(a0)
    80004824:	03079693          	slli	a3,a5,0x30
    80004828:	92c1                	srli	a3,a3,0x30
    8000482a:	4725                	li	a4,9
    8000482c:	0cd76b63          	bltu	a4,a3,80004902 <filewrite+0x140>
    80004830:	0792                	slli	a5,a5,0x4
    80004832:	0001c717          	auipc	a4,0x1c
    80004836:	37670713          	addi	a4,a4,886 # 80020ba8 <devsw>
    8000483a:	97ba                	add	a5,a5,a4
    8000483c:	679c                	ld	a5,8(a5)
    8000483e:	c7e1                	beqz	a5,80004906 <filewrite+0x144>
    ret = devsw[f->major].write(1, addr, n);
    80004840:	4505                	li	a0,1
    80004842:	9782                	jalr	a5
    80004844:	a841                	j	800048d4 <filewrite+0x112>
      if(n1 > max)
    80004846:	2981                	sext.w	s3,s3
      begin_op();
    80004848:	00000097          	auipc	ra,0x0
    8000484c:	884080e7          	jalr	-1916(ra) # 800040cc <begin_op>
      ilock(f->ip);
    80004850:	01893503          	ld	a0,24(s2)
    80004854:	fffff097          	auipc	ra,0xfffff
    80004858:	e8e080e7          	jalr	-370(ra) # 800036e2 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000485c:	874e                	mv	a4,s3
    8000485e:	02092683          	lw	a3,32(s2)
    80004862:	016a0633          	add	a2,s4,s6
    80004866:	85e2                	mv	a1,s8
    80004868:	01893503          	ld	a0,24(s2)
    8000486c:	fffff097          	auipc	ra,0xfffff
    80004870:	238080e7          	jalr	568(ra) # 80003aa4 <writei>
    80004874:	84aa                	mv	s1,a0
    80004876:	00a05763          	blez	a0,80004884 <filewrite+0xc2>
        f->off += r;
    8000487a:	02092783          	lw	a5,32(s2)
    8000487e:	9fa9                	addw	a5,a5,a0
    80004880:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004884:	01893503          	ld	a0,24(s2)
    80004888:	fffff097          	auipc	ra,0xfffff
    8000488c:	f20080e7          	jalr	-224(ra) # 800037a8 <iunlock>
      end_op();
    80004890:	00000097          	auipc	ra,0x0
    80004894:	8b6080e7          	jalr	-1866(ra) # 80004146 <end_op>

      if(r != n1){
    80004898:	02999563          	bne	s3,s1,800048c2 <filewrite+0x100>
        // error from writei
        break;
      }
      i += r;
    8000489c:	01448a3b          	addw	s4,s1,s4
    while(i < n){
    800048a0:	015a5963          	bge	s4,s5,800048b2 <filewrite+0xf0>
      int n1 = n - i;
    800048a4:	414a87bb          	subw	a5,s5,s4
    800048a8:	89be                	mv	s3,a5
      if(n1 > max)
    800048aa:	f8fbdee3          	bge	s7,a5,80004846 <filewrite+0x84>
    800048ae:	89e6                	mv	s3,s9
    800048b0:	bf59                	j	80004846 <filewrite+0x84>
    800048b2:	64a6                	ld	s1,72(sp)
    800048b4:	79e2                	ld	s3,56(sp)
    800048b6:	6be2                	ld	s7,24(sp)
    800048b8:	6c42                	ld	s8,16(sp)
    800048ba:	6ca2                	ld	s9,8(sp)
    800048bc:	a801                	j	800048cc <filewrite+0x10a>
    int i = 0;
    800048be:	4a01                	li	s4,0
    800048c0:	a031                	j	800048cc <filewrite+0x10a>
    800048c2:	64a6                	ld	s1,72(sp)
    800048c4:	79e2                	ld	s3,56(sp)
    800048c6:	6be2                	ld	s7,24(sp)
    800048c8:	6c42                	ld	s8,16(sp)
    800048ca:	6ca2                	ld	s9,8(sp)
    }
    ret = (i == n ? n : -1);
    800048cc:	034a9f63          	bne	s5,s4,8000490a <filewrite+0x148>
    800048d0:	8556                	mv	a0,s5
    800048d2:	7a42                	ld	s4,48(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800048d4:	60e6                	ld	ra,88(sp)
    800048d6:	6446                	ld	s0,80(sp)
    800048d8:	6906                	ld	s2,64(sp)
    800048da:	7aa2                	ld	s5,40(sp)
    800048dc:	7b02                	ld	s6,32(sp)
    800048de:	6125                	addi	sp,sp,96
    800048e0:	8082                	ret
    800048e2:	e4a6                	sd	s1,72(sp)
    800048e4:	fc4e                	sd	s3,56(sp)
    800048e6:	f852                	sd	s4,48(sp)
    800048e8:	ec5e                	sd	s7,24(sp)
    800048ea:	e862                	sd	s8,16(sp)
    800048ec:	e466                	sd	s9,8(sp)
    panic("filewrite");
    800048ee:	00004517          	auipc	a0,0x4
    800048f2:	cb250513          	addi	a0,a0,-846 # 800085a0 <etext+0x5a0>
    800048f6:	ffffc097          	auipc	ra,0xffffc
    800048fa:	c6a080e7          	jalr	-918(ra) # 80000560 <panic>
    return -1;
    800048fe:	557d                	li	a0,-1
}
    80004900:	8082                	ret
      return -1;
    80004902:	557d                	li	a0,-1
    80004904:	bfc1                	j	800048d4 <filewrite+0x112>
    80004906:	557d                	li	a0,-1
    80004908:	b7f1                	j	800048d4 <filewrite+0x112>
    ret = (i == n ? n : -1);
    8000490a:	557d                	li	a0,-1
    8000490c:	7a42                	ld	s4,48(sp)
    8000490e:	b7d9                	j	800048d4 <filewrite+0x112>

0000000080004910 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004910:	7179                	addi	sp,sp,-48
    80004912:	f406                	sd	ra,40(sp)
    80004914:	f022                	sd	s0,32(sp)
    80004916:	ec26                	sd	s1,24(sp)
    80004918:	e052                	sd	s4,0(sp)
    8000491a:	1800                	addi	s0,sp,48
    8000491c:	84aa                	mv	s1,a0
    8000491e:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004920:	0005b023          	sd	zero,0(a1)
    80004924:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004928:	00000097          	auipc	ra,0x0
    8000492c:	bb8080e7          	jalr	-1096(ra) # 800044e0 <filealloc>
    80004930:	e088                	sd	a0,0(s1)
    80004932:	cd49                	beqz	a0,800049cc <pipealloc+0xbc>
    80004934:	00000097          	auipc	ra,0x0
    80004938:	bac080e7          	jalr	-1108(ra) # 800044e0 <filealloc>
    8000493c:	00aa3023          	sd	a0,0(s4)
    80004940:	c141                	beqz	a0,800049c0 <pipealloc+0xb0>
    80004942:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004944:	ffffc097          	auipc	ra,0xffffc
    80004948:	206080e7          	jalr	518(ra) # 80000b4a <kalloc>
    8000494c:	892a                	mv	s2,a0
    8000494e:	c13d                	beqz	a0,800049b4 <pipealloc+0xa4>
    80004950:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004952:	4985                	li	s3,1
    80004954:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004958:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000495c:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004960:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004964:	00004597          	auipc	a1,0x4
    80004968:	c4c58593          	addi	a1,a1,-948 # 800085b0 <etext+0x5b0>
    8000496c:	ffffc097          	auipc	ra,0xffffc
    80004970:	23e080e7          	jalr	574(ra) # 80000baa <initlock>
  (*f0)->type = FD_PIPE;
    80004974:	609c                	ld	a5,0(s1)
    80004976:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    8000497a:	609c                	ld	a5,0(s1)
    8000497c:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004980:	609c                	ld	a5,0(s1)
    80004982:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004986:	609c                	ld	a5,0(s1)
    80004988:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    8000498c:	000a3783          	ld	a5,0(s4)
    80004990:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004994:	000a3783          	ld	a5,0(s4)
    80004998:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    8000499c:	000a3783          	ld	a5,0(s4)
    800049a0:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800049a4:	000a3783          	ld	a5,0(s4)
    800049a8:	0127b823          	sd	s2,16(a5)
  return 0;
    800049ac:	4501                	li	a0,0
    800049ae:	6942                	ld	s2,16(sp)
    800049b0:	69a2                	ld	s3,8(sp)
    800049b2:	a03d                	j	800049e0 <pipealloc+0xd0>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    800049b4:	6088                	ld	a0,0(s1)
    800049b6:	c119                	beqz	a0,800049bc <pipealloc+0xac>
    800049b8:	6942                	ld	s2,16(sp)
    800049ba:	a029                	j	800049c4 <pipealloc+0xb4>
    800049bc:	6942                	ld	s2,16(sp)
    800049be:	a039                	j	800049cc <pipealloc+0xbc>
    800049c0:	6088                	ld	a0,0(s1)
    800049c2:	c50d                	beqz	a0,800049ec <pipealloc+0xdc>
    fileclose(*f0);
    800049c4:	00000097          	auipc	ra,0x0
    800049c8:	bd8080e7          	jalr	-1064(ra) # 8000459c <fileclose>
  if(*f1)
    800049cc:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800049d0:	557d                	li	a0,-1
  if(*f1)
    800049d2:	c799                	beqz	a5,800049e0 <pipealloc+0xd0>
    fileclose(*f1);
    800049d4:	853e                	mv	a0,a5
    800049d6:	00000097          	auipc	ra,0x0
    800049da:	bc6080e7          	jalr	-1082(ra) # 8000459c <fileclose>
  return -1;
    800049de:	557d                	li	a0,-1
}
    800049e0:	70a2                	ld	ra,40(sp)
    800049e2:	7402                	ld	s0,32(sp)
    800049e4:	64e2                	ld	s1,24(sp)
    800049e6:	6a02                	ld	s4,0(sp)
    800049e8:	6145                	addi	sp,sp,48
    800049ea:	8082                	ret
  return -1;
    800049ec:	557d                	li	a0,-1
    800049ee:	bfcd                	j	800049e0 <pipealloc+0xd0>

00000000800049f0 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800049f0:	1101                	addi	sp,sp,-32
    800049f2:	ec06                	sd	ra,24(sp)
    800049f4:	e822                	sd	s0,16(sp)
    800049f6:	e426                	sd	s1,8(sp)
    800049f8:	e04a                	sd	s2,0(sp)
    800049fa:	1000                	addi	s0,sp,32
    800049fc:	84aa                	mv	s1,a0
    800049fe:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004a00:	ffffc097          	auipc	ra,0xffffc
    80004a04:	23e080e7          	jalr	574(ra) # 80000c3e <acquire>
  if(writable){
    80004a08:	02090d63          	beqz	s2,80004a42 <pipeclose+0x52>
    pi->writeopen = 0;
    80004a0c:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004a10:	21848513          	addi	a0,s1,536
    80004a14:	ffffd097          	auipc	ra,0xffffd
    80004a18:	762080e7          	jalr	1890(ra) # 80002176 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004a1c:	2204b783          	ld	a5,544(s1)
    80004a20:	eb95                	bnez	a5,80004a54 <pipeclose+0x64>
    release(&pi->lock);
    80004a22:	8526                	mv	a0,s1
    80004a24:	ffffc097          	auipc	ra,0xffffc
    80004a28:	2ca080e7          	jalr	714(ra) # 80000cee <release>
    kfree((char*)pi);
    80004a2c:	8526                	mv	a0,s1
    80004a2e:	ffffc097          	auipc	ra,0xffffc
    80004a32:	01e080e7          	jalr	30(ra) # 80000a4c <kfree>
  } else
    release(&pi->lock);
}
    80004a36:	60e2                	ld	ra,24(sp)
    80004a38:	6442                	ld	s0,16(sp)
    80004a3a:	64a2                	ld	s1,8(sp)
    80004a3c:	6902                	ld	s2,0(sp)
    80004a3e:	6105                	addi	sp,sp,32
    80004a40:	8082                	ret
    pi->readopen = 0;
    80004a42:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004a46:	21c48513          	addi	a0,s1,540
    80004a4a:	ffffd097          	auipc	ra,0xffffd
    80004a4e:	72c080e7          	jalr	1836(ra) # 80002176 <wakeup>
    80004a52:	b7e9                	j	80004a1c <pipeclose+0x2c>
    release(&pi->lock);
    80004a54:	8526                	mv	a0,s1
    80004a56:	ffffc097          	auipc	ra,0xffffc
    80004a5a:	298080e7          	jalr	664(ra) # 80000cee <release>
}
    80004a5e:	bfe1                	j	80004a36 <pipeclose+0x46>

0000000080004a60 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004a60:	7159                	addi	sp,sp,-112
    80004a62:	f486                	sd	ra,104(sp)
    80004a64:	f0a2                	sd	s0,96(sp)
    80004a66:	eca6                	sd	s1,88(sp)
    80004a68:	e8ca                	sd	s2,80(sp)
    80004a6a:	e4ce                	sd	s3,72(sp)
    80004a6c:	e0d2                	sd	s4,64(sp)
    80004a6e:	fc56                	sd	s5,56(sp)
    80004a70:	1880                	addi	s0,sp,112
    80004a72:	84aa                	mv	s1,a0
    80004a74:	8aae                	mv	s5,a1
    80004a76:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004a78:	ffffd097          	auipc	ra,0xffffd
    80004a7c:	ff0080e7          	jalr	-16(ra) # 80001a68 <myproc>
    80004a80:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004a82:	8526                	mv	a0,s1
    80004a84:	ffffc097          	auipc	ra,0xffffc
    80004a88:	1ba080e7          	jalr	442(ra) # 80000c3e <acquire>
  while(i < n){
    80004a8c:	0f405063          	blez	s4,80004b6c <pipewrite+0x10c>
    80004a90:	f85a                	sd	s6,48(sp)
    80004a92:	f45e                	sd	s7,40(sp)
    80004a94:	f062                	sd	s8,32(sp)
    80004a96:	ec66                	sd	s9,24(sp)
    80004a98:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004a9a:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004a9c:	f9f40c13          	addi	s8,s0,-97
    80004aa0:	4b85                	li	s7,1
    80004aa2:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004aa4:	21848d13          	addi	s10,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004aa8:	21c48c93          	addi	s9,s1,540
    80004aac:	a099                	j	80004af2 <pipewrite+0x92>
      release(&pi->lock);
    80004aae:	8526                	mv	a0,s1
    80004ab0:	ffffc097          	auipc	ra,0xffffc
    80004ab4:	23e080e7          	jalr	574(ra) # 80000cee <release>
      return -1;
    80004ab8:	597d                	li	s2,-1
    80004aba:	7b42                	ld	s6,48(sp)
    80004abc:	7ba2                	ld	s7,40(sp)
    80004abe:	7c02                	ld	s8,32(sp)
    80004ac0:	6ce2                	ld	s9,24(sp)
    80004ac2:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004ac4:	854a                	mv	a0,s2
    80004ac6:	70a6                	ld	ra,104(sp)
    80004ac8:	7406                	ld	s0,96(sp)
    80004aca:	64e6                	ld	s1,88(sp)
    80004acc:	6946                	ld	s2,80(sp)
    80004ace:	69a6                	ld	s3,72(sp)
    80004ad0:	6a06                	ld	s4,64(sp)
    80004ad2:	7ae2                	ld	s5,56(sp)
    80004ad4:	6165                	addi	sp,sp,112
    80004ad6:	8082                	ret
      wakeup(&pi->nread);
    80004ad8:	856a                	mv	a0,s10
    80004ada:	ffffd097          	auipc	ra,0xffffd
    80004ade:	69c080e7          	jalr	1692(ra) # 80002176 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004ae2:	85a6                	mv	a1,s1
    80004ae4:	8566                	mv	a0,s9
    80004ae6:	ffffd097          	auipc	ra,0xffffd
    80004aea:	62c080e7          	jalr	1580(ra) # 80002112 <sleep>
  while(i < n){
    80004aee:	05495e63          	bge	s2,s4,80004b4a <pipewrite+0xea>
    if(pi->readopen == 0 || killed(pr)){
    80004af2:	2204a783          	lw	a5,544(s1)
    80004af6:	dfc5                	beqz	a5,80004aae <pipewrite+0x4e>
    80004af8:	854e                	mv	a0,s3
    80004afa:	ffffe097          	auipc	ra,0xffffe
    80004afe:	8c0080e7          	jalr	-1856(ra) # 800023ba <killed>
    80004b02:	f555                	bnez	a0,80004aae <pipewrite+0x4e>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80004b04:	2184a783          	lw	a5,536(s1)
    80004b08:	21c4a703          	lw	a4,540(s1)
    80004b0c:	2007879b          	addiw	a5,a5,512
    80004b10:	fcf704e3          	beq	a4,a5,80004ad8 <pipewrite+0x78>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004b14:	86de                	mv	a3,s7
    80004b16:	01590633          	add	a2,s2,s5
    80004b1a:	85e2                	mv	a1,s8
    80004b1c:	0509b503          	ld	a0,80(s3)
    80004b20:	ffffd097          	auipc	ra,0xffffd
    80004b24:	c7c080e7          	jalr	-900(ra) # 8000179c <copyin>
    80004b28:	05650463          	beq	a0,s6,80004b70 <pipewrite+0x110>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004b2c:	21c4a783          	lw	a5,540(s1)
    80004b30:	0017871b          	addiw	a4,a5,1
    80004b34:	20e4ae23          	sw	a4,540(s1)
    80004b38:	1ff7f793          	andi	a5,a5,511
    80004b3c:	97a6                	add	a5,a5,s1
    80004b3e:	f9f44703          	lbu	a4,-97(s0)
    80004b42:	00e78c23          	sb	a4,24(a5)
      i++;
    80004b46:	2905                	addiw	s2,s2,1
    80004b48:	b75d                	j	80004aee <pipewrite+0x8e>
    80004b4a:	7b42                	ld	s6,48(sp)
    80004b4c:	7ba2                	ld	s7,40(sp)
    80004b4e:	7c02                	ld	s8,32(sp)
    80004b50:	6ce2                	ld	s9,24(sp)
    80004b52:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004b54:	21848513          	addi	a0,s1,536
    80004b58:	ffffd097          	auipc	ra,0xffffd
    80004b5c:	61e080e7          	jalr	1566(ra) # 80002176 <wakeup>
  release(&pi->lock);
    80004b60:	8526                	mv	a0,s1
    80004b62:	ffffc097          	auipc	ra,0xffffc
    80004b66:	18c080e7          	jalr	396(ra) # 80000cee <release>
  return i;
    80004b6a:	bfa9                	j	80004ac4 <pipewrite+0x64>
  int i = 0;
    80004b6c:	4901                	li	s2,0
    80004b6e:	b7dd                	j	80004b54 <pipewrite+0xf4>
    80004b70:	7b42                	ld	s6,48(sp)
    80004b72:	7ba2                	ld	s7,40(sp)
    80004b74:	7c02                	ld	s8,32(sp)
    80004b76:	6ce2                	ld	s9,24(sp)
    80004b78:	6d42                	ld	s10,16(sp)
    80004b7a:	bfe9                	j	80004b54 <pipewrite+0xf4>

0000000080004b7c <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004b7c:	711d                	addi	sp,sp,-96
    80004b7e:	ec86                	sd	ra,88(sp)
    80004b80:	e8a2                	sd	s0,80(sp)
    80004b82:	e4a6                	sd	s1,72(sp)
    80004b84:	e0ca                	sd	s2,64(sp)
    80004b86:	fc4e                	sd	s3,56(sp)
    80004b88:	f852                	sd	s4,48(sp)
    80004b8a:	f456                	sd	s5,40(sp)
    80004b8c:	1080                	addi	s0,sp,96
    80004b8e:	84aa                	mv	s1,a0
    80004b90:	892e                	mv	s2,a1
    80004b92:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004b94:	ffffd097          	auipc	ra,0xffffd
    80004b98:	ed4080e7          	jalr	-300(ra) # 80001a68 <myproc>
    80004b9c:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004b9e:	8526                	mv	a0,s1
    80004ba0:	ffffc097          	auipc	ra,0xffffc
    80004ba4:	09e080e7          	jalr	158(ra) # 80000c3e <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004ba8:	2184a703          	lw	a4,536(s1)
    80004bac:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004bb0:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004bb4:	02f71b63          	bne	a4,a5,80004bea <piperead+0x6e>
    80004bb8:	2244a783          	lw	a5,548(s1)
    80004bbc:	c3b1                	beqz	a5,80004c00 <piperead+0x84>
    if(killed(pr)){
    80004bbe:	8552                	mv	a0,s4
    80004bc0:	ffffd097          	auipc	ra,0xffffd
    80004bc4:	7fa080e7          	jalr	2042(ra) # 800023ba <killed>
    80004bc8:	e50d                	bnez	a0,80004bf2 <piperead+0x76>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004bca:	85a6                	mv	a1,s1
    80004bcc:	854e                	mv	a0,s3
    80004bce:	ffffd097          	auipc	ra,0xffffd
    80004bd2:	544080e7          	jalr	1348(ra) # 80002112 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004bd6:	2184a703          	lw	a4,536(s1)
    80004bda:	21c4a783          	lw	a5,540(s1)
    80004bde:	fcf70de3          	beq	a4,a5,80004bb8 <piperead+0x3c>
    80004be2:	f05a                	sd	s6,32(sp)
    80004be4:	ec5e                	sd	s7,24(sp)
    80004be6:	e862                	sd	s8,16(sp)
    80004be8:	a839                	j	80004c06 <piperead+0x8a>
    80004bea:	f05a                	sd	s6,32(sp)
    80004bec:	ec5e                	sd	s7,24(sp)
    80004bee:	e862                	sd	s8,16(sp)
    80004bf0:	a819                	j	80004c06 <piperead+0x8a>
      release(&pi->lock);
    80004bf2:	8526                	mv	a0,s1
    80004bf4:	ffffc097          	auipc	ra,0xffffc
    80004bf8:	0fa080e7          	jalr	250(ra) # 80000cee <release>
      return -1;
    80004bfc:	59fd                	li	s3,-1
    80004bfe:	a895                	j	80004c72 <piperead+0xf6>
    80004c00:	f05a                	sd	s6,32(sp)
    80004c02:	ec5e                	sd	s7,24(sp)
    80004c04:	e862                	sd	s8,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004c06:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004c08:	faf40c13          	addi	s8,s0,-81
    80004c0c:	4b85                	li	s7,1
    80004c0e:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004c10:	05505363          	blez	s5,80004c56 <piperead+0xda>
    if(pi->nread == pi->nwrite)
    80004c14:	2184a783          	lw	a5,536(s1)
    80004c18:	21c4a703          	lw	a4,540(s1)
    80004c1c:	02f70d63          	beq	a4,a5,80004c56 <piperead+0xda>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004c20:	0017871b          	addiw	a4,a5,1
    80004c24:	20e4ac23          	sw	a4,536(s1)
    80004c28:	1ff7f793          	andi	a5,a5,511
    80004c2c:	97a6                	add	a5,a5,s1
    80004c2e:	0187c783          	lbu	a5,24(a5)
    80004c32:	faf407a3          	sb	a5,-81(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004c36:	86de                	mv	a3,s7
    80004c38:	8662                	mv	a2,s8
    80004c3a:	85ca                	mv	a1,s2
    80004c3c:	050a3503          	ld	a0,80(s4)
    80004c40:	ffffd097          	auipc	ra,0xffffd
    80004c44:	ad0080e7          	jalr	-1328(ra) # 80001710 <copyout>
    80004c48:	01650763          	beq	a0,s6,80004c56 <piperead+0xda>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004c4c:	2985                	addiw	s3,s3,1
    80004c4e:	0905                	addi	s2,s2,1
    80004c50:	fd3a92e3          	bne	s5,s3,80004c14 <piperead+0x98>
    80004c54:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004c56:	21c48513          	addi	a0,s1,540
    80004c5a:	ffffd097          	auipc	ra,0xffffd
    80004c5e:	51c080e7          	jalr	1308(ra) # 80002176 <wakeup>
  release(&pi->lock);
    80004c62:	8526                	mv	a0,s1
    80004c64:	ffffc097          	auipc	ra,0xffffc
    80004c68:	08a080e7          	jalr	138(ra) # 80000cee <release>
    80004c6c:	7b02                	ld	s6,32(sp)
    80004c6e:	6be2                	ld	s7,24(sp)
    80004c70:	6c42                	ld	s8,16(sp)
  return i;
}
    80004c72:	854e                	mv	a0,s3
    80004c74:	60e6                	ld	ra,88(sp)
    80004c76:	6446                	ld	s0,80(sp)
    80004c78:	64a6                	ld	s1,72(sp)
    80004c7a:	6906                	ld	s2,64(sp)
    80004c7c:	79e2                	ld	s3,56(sp)
    80004c7e:	7a42                	ld	s4,48(sp)
    80004c80:	7aa2                	ld	s5,40(sp)
    80004c82:	6125                	addi	sp,sp,96
    80004c84:	8082                	ret

0000000080004c86 <flags2perm>:
#include "elf.h"

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

int flags2perm(int flags)
{
    80004c86:	1141                	addi	sp,sp,-16
    80004c88:	e406                	sd	ra,8(sp)
    80004c8a:	e022                	sd	s0,0(sp)
    80004c8c:	0800                	addi	s0,sp,16
    80004c8e:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    80004c90:	0035151b          	slliw	a0,a0,0x3
    80004c94:	8921                	andi	a0,a0,8
      perm = PTE_X;
    if(flags & 0x2)
    80004c96:	8b89                	andi	a5,a5,2
    80004c98:	c399                	beqz	a5,80004c9e <flags2perm+0x18>
      perm |= PTE_W;
    80004c9a:	00456513          	ori	a0,a0,4
    return perm;
}
    80004c9e:	60a2                	ld	ra,8(sp)
    80004ca0:	6402                	ld	s0,0(sp)
    80004ca2:	0141                	addi	sp,sp,16
    80004ca4:	8082                	ret

0000000080004ca6 <exec>:

int
exec(char *path, char **argv)
{
    80004ca6:	de010113          	addi	sp,sp,-544
    80004caa:	20113c23          	sd	ra,536(sp)
    80004cae:	20813823          	sd	s0,528(sp)
    80004cb2:	20913423          	sd	s1,520(sp)
    80004cb6:	21213023          	sd	s2,512(sp)
    80004cba:	1400                	addi	s0,sp,544
    80004cbc:	892a                	mv	s2,a0
    80004cbe:	dea43823          	sd	a0,-528(s0)
    80004cc2:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004cc6:	ffffd097          	auipc	ra,0xffffd
    80004cca:	da2080e7          	jalr	-606(ra) # 80001a68 <myproc>
    80004cce:	84aa                	mv	s1,a0

  begin_op();
    80004cd0:	fffff097          	auipc	ra,0xfffff
    80004cd4:	3fc080e7          	jalr	1020(ra) # 800040cc <begin_op>

  if((ip = namei(path)) == 0){
    80004cd8:	854a                	mv	a0,s2
    80004cda:	fffff097          	auipc	ra,0xfffff
    80004cde:	1ec080e7          	jalr	492(ra) # 80003ec6 <namei>
    80004ce2:	c525                	beqz	a0,80004d4a <exec+0xa4>
    80004ce4:	fbd2                	sd	s4,496(sp)
    80004ce6:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004ce8:	fffff097          	auipc	ra,0xfffff
    80004cec:	9fa080e7          	jalr	-1542(ra) # 800036e2 <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004cf0:	04000713          	li	a4,64
    80004cf4:	4681                	li	a3,0
    80004cf6:	e5040613          	addi	a2,s0,-432
    80004cfa:	4581                	li	a1,0
    80004cfc:	8552                	mv	a0,s4
    80004cfe:	fffff097          	auipc	ra,0xfffff
    80004d02:	ca0080e7          	jalr	-864(ra) # 8000399e <readi>
    80004d06:	04000793          	li	a5,64
    80004d0a:	00f51a63          	bne	a0,a5,80004d1e <exec+0x78>
    goto bad;

  if(elf.magic != ELF_MAGIC)
    80004d0e:	e5042703          	lw	a4,-432(s0)
    80004d12:	464c47b7          	lui	a5,0x464c4
    80004d16:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004d1a:	02f70e63          	beq	a4,a5,80004d56 <exec+0xb0>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004d1e:	8552                	mv	a0,s4
    80004d20:	fffff097          	auipc	ra,0xfffff
    80004d24:	c28080e7          	jalr	-984(ra) # 80003948 <iunlockput>
    end_op();
    80004d28:	fffff097          	auipc	ra,0xfffff
    80004d2c:	41e080e7          	jalr	1054(ra) # 80004146 <end_op>
  }
  return -1;
    80004d30:	557d                	li	a0,-1
    80004d32:	7a5e                	ld	s4,496(sp)
}
    80004d34:	21813083          	ld	ra,536(sp)
    80004d38:	21013403          	ld	s0,528(sp)
    80004d3c:	20813483          	ld	s1,520(sp)
    80004d40:	20013903          	ld	s2,512(sp)
    80004d44:	22010113          	addi	sp,sp,544
    80004d48:	8082                	ret
    end_op();
    80004d4a:	fffff097          	auipc	ra,0xfffff
    80004d4e:	3fc080e7          	jalr	1020(ra) # 80004146 <end_op>
    return -1;
    80004d52:	557d                	li	a0,-1
    80004d54:	b7c5                	j	80004d34 <exec+0x8e>
    80004d56:	f3da                	sd	s6,480(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80004d58:	8526                	mv	a0,s1
    80004d5a:	ffffd097          	auipc	ra,0xffffd
    80004d5e:	dd2080e7          	jalr	-558(ra) # 80001b2c <proc_pagetable>
    80004d62:	8b2a                	mv	s6,a0
    80004d64:	2c050163          	beqz	a0,80005026 <exec+0x380>
    80004d68:	ffce                	sd	s3,504(sp)
    80004d6a:	f7d6                	sd	s5,488(sp)
    80004d6c:	efde                	sd	s7,472(sp)
    80004d6e:	ebe2                	sd	s8,464(sp)
    80004d70:	e7e6                	sd	s9,456(sp)
    80004d72:	e3ea                	sd	s10,448(sp)
    80004d74:	ff6e                	sd	s11,440(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004d76:	e7042683          	lw	a3,-400(s0)
    80004d7a:	e8845783          	lhu	a5,-376(s0)
    80004d7e:	10078363          	beqz	a5,80004e84 <exec+0x1de>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004d82:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004d84:	4d01                	li	s10,0
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004d86:	03800d93          	li	s11,56
    if(ph.vaddr % PGSIZE != 0)
    80004d8a:	6c85                	lui	s9,0x1
    80004d8c:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004d90:	def43423          	sd	a5,-536(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80004d94:	6a85                	lui	s5,0x1
    80004d96:	a0b5                	j	80004e02 <exec+0x15c>
      panic("loadseg: address should exist");
    80004d98:	00004517          	auipc	a0,0x4
    80004d9c:	82050513          	addi	a0,a0,-2016 # 800085b8 <etext+0x5b8>
    80004da0:	ffffb097          	auipc	ra,0xffffb
    80004da4:	7c0080e7          	jalr	1984(ra) # 80000560 <panic>
    if(sz - i < PGSIZE)
    80004da8:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004daa:	874a                	mv	a4,s2
    80004dac:	009c06bb          	addw	a3,s8,s1
    80004db0:	4581                	li	a1,0
    80004db2:	8552                	mv	a0,s4
    80004db4:	fffff097          	auipc	ra,0xfffff
    80004db8:	bea080e7          	jalr	-1046(ra) # 8000399e <readi>
    80004dbc:	26a91963          	bne	s2,a0,8000502e <exec+0x388>
  for(i = 0; i < sz; i += PGSIZE){
    80004dc0:	009a84bb          	addw	s1,s5,s1
    80004dc4:	0334f463          	bgeu	s1,s3,80004dec <exec+0x146>
    pa = walkaddr(pagetable, va + i);
    80004dc8:	02049593          	slli	a1,s1,0x20
    80004dcc:	9181                	srli	a1,a1,0x20
    80004dce:	95de                	add	a1,a1,s7
    80004dd0:	855a                	mv	a0,s6
    80004dd2:	ffffc097          	auipc	ra,0xffffc
    80004dd6:	306080e7          	jalr	774(ra) # 800010d8 <walkaddr>
    80004dda:	862a                	mv	a2,a0
    if(pa == 0)
    80004ddc:	dd55                	beqz	a0,80004d98 <exec+0xf2>
    if(sz - i < PGSIZE)
    80004dde:	409987bb          	subw	a5,s3,s1
    80004de2:	893e                	mv	s2,a5
    80004de4:	fcfcf2e3          	bgeu	s9,a5,80004da8 <exec+0x102>
    80004de8:	8956                	mv	s2,s5
    80004dea:	bf7d                	j	80004da8 <exec+0x102>
    sz = sz1;
    80004dec:	df843903          	ld	s2,-520(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004df0:	2d05                	addiw	s10,s10,1
    80004df2:	e0843783          	ld	a5,-504(s0)
    80004df6:	0387869b          	addiw	a3,a5,56
    80004dfa:	e8845783          	lhu	a5,-376(s0)
    80004dfe:	08fd5463          	bge	s10,a5,80004e86 <exec+0x1e0>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004e02:	e0d43423          	sd	a3,-504(s0)
    80004e06:	876e                	mv	a4,s11
    80004e08:	e1840613          	addi	a2,s0,-488
    80004e0c:	4581                	li	a1,0
    80004e0e:	8552                	mv	a0,s4
    80004e10:	fffff097          	auipc	ra,0xfffff
    80004e14:	b8e080e7          	jalr	-1138(ra) # 8000399e <readi>
    80004e18:	21b51963          	bne	a0,s11,8000502a <exec+0x384>
    if(ph.type != ELF_PROG_LOAD)
    80004e1c:	e1842783          	lw	a5,-488(s0)
    80004e20:	4705                	li	a4,1
    80004e22:	fce797e3          	bne	a5,a4,80004df0 <exec+0x14a>
    if(ph.memsz < ph.filesz)
    80004e26:	e4043483          	ld	s1,-448(s0)
    80004e2a:	e3843783          	ld	a5,-456(s0)
    80004e2e:	22f4e063          	bltu	s1,a5,8000504e <exec+0x3a8>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004e32:	e2843783          	ld	a5,-472(s0)
    80004e36:	94be                	add	s1,s1,a5
    80004e38:	20f4ee63          	bltu	s1,a5,80005054 <exec+0x3ae>
    if(ph.vaddr % PGSIZE != 0)
    80004e3c:	de843703          	ld	a4,-536(s0)
    80004e40:	8ff9                	and	a5,a5,a4
    80004e42:	20079c63          	bnez	a5,8000505a <exec+0x3b4>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004e46:	e1c42503          	lw	a0,-484(s0)
    80004e4a:	00000097          	auipc	ra,0x0
    80004e4e:	e3c080e7          	jalr	-452(ra) # 80004c86 <flags2perm>
    80004e52:	86aa                	mv	a3,a0
    80004e54:	8626                	mv	a2,s1
    80004e56:	85ca                	mv	a1,s2
    80004e58:	855a                	mv	a0,s6
    80004e5a:	ffffc097          	auipc	ra,0xffffc
    80004e5e:	642080e7          	jalr	1602(ra) # 8000149c <uvmalloc>
    80004e62:	dea43c23          	sd	a0,-520(s0)
    80004e66:	1e050d63          	beqz	a0,80005060 <exec+0x3ba>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004e6a:	e2843b83          	ld	s7,-472(s0)
    80004e6e:	e2042c03          	lw	s8,-480(s0)
    80004e72:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004e76:	00098463          	beqz	s3,80004e7e <exec+0x1d8>
    80004e7a:	4481                	li	s1,0
    80004e7c:	b7b1                	j	80004dc8 <exec+0x122>
    sz = sz1;
    80004e7e:	df843903          	ld	s2,-520(s0)
    80004e82:	b7bd                	j	80004df0 <exec+0x14a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004e84:	4901                	li	s2,0
  iunlockput(ip);
    80004e86:	8552                	mv	a0,s4
    80004e88:	fffff097          	auipc	ra,0xfffff
    80004e8c:	ac0080e7          	jalr	-1344(ra) # 80003948 <iunlockput>
  end_op();
    80004e90:	fffff097          	auipc	ra,0xfffff
    80004e94:	2b6080e7          	jalr	694(ra) # 80004146 <end_op>
  p = myproc();
    80004e98:	ffffd097          	auipc	ra,0xffffd
    80004e9c:	bd0080e7          	jalr	-1072(ra) # 80001a68 <myproc>
    80004ea0:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004ea2:	04853d03          	ld	s10,72(a0)
  sz = PGROUNDUP(sz);
    80004ea6:	6985                	lui	s3,0x1
    80004ea8:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80004eaa:	99ca                	add	s3,s3,s2
    80004eac:	77fd                	lui	a5,0xfffff
    80004eae:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE, PTE_W)) == 0)
    80004eb2:	4691                	li	a3,4
    80004eb4:	6609                	lui	a2,0x2
    80004eb6:	964e                	add	a2,a2,s3
    80004eb8:	85ce                	mv	a1,s3
    80004eba:	855a                	mv	a0,s6
    80004ebc:	ffffc097          	auipc	ra,0xffffc
    80004ec0:	5e0080e7          	jalr	1504(ra) # 8000149c <uvmalloc>
    80004ec4:	8a2a                	mv	s4,a0
    80004ec6:	e115                	bnez	a0,80004eea <exec+0x244>
    proc_freepagetable(pagetable, sz);
    80004ec8:	85ce                	mv	a1,s3
    80004eca:	855a                	mv	a0,s6
    80004ecc:	ffffd097          	auipc	ra,0xffffd
    80004ed0:	cfc080e7          	jalr	-772(ra) # 80001bc8 <proc_freepagetable>
  return -1;
    80004ed4:	557d                	li	a0,-1
    80004ed6:	79fe                	ld	s3,504(sp)
    80004ed8:	7a5e                	ld	s4,496(sp)
    80004eda:	7abe                	ld	s5,488(sp)
    80004edc:	7b1e                	ld	s6,480(sp)
    80004ede:	6bfe                	ld	s7,472(sp)
    80004ee0:	6c5e                	ld	s8,464(sp)
    80004ee2:	6cbe                	ld	s9,456(sp)
    80004ee4:	6d1e                	ld	s10,448(sp)
    80004ee6:	7dfa                	ld	s11,440(sp)
    80004ee8:	b5b1                	j	80004d34 <exec+0x8e>
  uvmclear(pagetable, sz-2*PGSIZE);
    80004eea:	75f9                	lui	a1,0xffffe
    80004eec:	95aa                	add	a1,a1,a0
    80004eee:	855a                	mv	a0,s6
    80004ef0:	ffffc097          	auipc	ra,0xffffc
    80004ef4:	7ee080e7          	jalr	2030(ra) # 800016de <uvmclear>
  stackbase = sp - PGSIZE;
    80004ef8:	7bfd                	lui	s7,0xfffff
    80004efa:	9bd2                	add	s7,s7,s4
  for(argc = 0; argv[argc]; argc++) {
    80004efc:	e0043783          	ld	a5,-512(s0)
    80004f00:	6388                	ld	a0,0(a5)
  sp = sz;
    80004f02:	8952                	mv	s2,s4
  for(argc = 0; argv[argc]; argc++) {
    80004f04:	4481                	li	s1,0
    ustack[argc] = sp;
    80004f06:	e9040c93          	addi	s9,s0,-368
    if(argc >= MAXARG)
    80004f0a:	02000c13          	li	s8,32
  for(argc = 0; argv[argc]; argc++) {
    80004f0e:	c135                	beqz	a0,80004f72 <exec+0x2cc>
    sp -= strlen(argv[argc]) + 1;
    80004f10:	ffffc097          	auipc	ra,0xffffc
    80004f14:	fb2080e7          	jalr	-78(ra) # 80000ec2 <strlen>
    80004f18:	0015079b          	addiw	a5,a0,1
    80004f1c:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004f20:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004f24:	15796163          	bltu	s2,s7,80005066 <exec+0x3c0>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004f28:	e0043d83          	ld	s11,-512(s0)
    80004f2c:	000db983          	ld	s3,0(s11)
    80004f30:	854e                	mv	a0,s3
    80004f32:	ffffc097          	auipc	ra,0xffffc
    80004f36:	f90080e7          	jalr	-112(ra) # 80000ec2 <strlen>
    80004f3a:	0015069b          	addiw	a3,a0,1
    80004f3e:	864e                	mv	a2,s3
    80004f40:	85ca                	mv	a1,s2
    80004f42:	855a                	mv	a0,s6
    80004f44:	ffffc097          	auipc	ra,0xffffc
    80004f48:	7cc080e7          	jalr	1996(ra) # 80001710 <copyout>
    80004f4c:	10054f63          	bltz	a0,8000506a <exec+0x3c4>
    ustack[argc] = sp;
    80004f50:	00349793          	slli	a5,s1,0x3
    80004f54:	97e6                	add	a5,a5,s9
    80004f56:	0127b023          	sd	s2,0(a5) # fffffffffffff000 <end+0xffffffff7ffdd2c0>
  for(argc = 0; argv[argc]; argc++) {
    80004f5a:	0485                	addi	s1,s1,1
    80004f5c:	008d8793          	addi	a5,s11,8
    80004f60:	e0f43023          	sd	a5,-512(s0)
    80004f64:	008db503          	ld	a0,8(s11)
    80004f68:	c509                	beqz	a0,80004f72 <exec+0x2cc>
    if(argc >= MAXARG)
    80004f6a:	fb8493e3          	bne	s1,s8,80004f10 <exec+0x26a>
  sz = sz1;
    80004f6e:	89d2                	mv	s3,s4
    80004f70:	bfa1                	j	80004ec8 <exec+0x222>
  ustack[argc] = 0;
    80004f72:	00349793          	slli	a5,s1,0x3
    80004f76:	f9078793          	addi	a5,a5,-112
    80004f7a:	97a2                	add	a5,a5,s0
    80004f7c:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004f80:	00148693          	addi	a3,s1,1
    80004f84:	068e                	slli	a3,a3,0x3
    80004f86:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004f8a:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004f8e:	89d2                	mv	s3,s4
  if(sp < stackbase)
    80004f90:	f3796ce3          	bltu	s2,s7,80004ec8 <exec+0x222>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004f94:	e9040613          	addi	a2,s0,-368
    80004f98:	85ca                	mv	a1,s2
    80004f9a:	855a                	mv	a0,s6
    80004f9c:	ffffc097          	auipc	ra,0xffffc
    80004fa0:	774080e7          	jalr	1908(ra) # 80001710 <copyout>
    80004fa4:	f20542e3          	bltz	a0,80004ec8 <exec+0x222>
  p->trapframe->a1 = sp;
    80004fa8:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80004fac:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80004fb0:	df043783          	ld	a5,-528(s0)
    80004fb4:	0007c703          	lbu	a4,0(a5)
    80004fb8:	cf11                	beqz	a4,80004fd4 <exec+0x32e>
    80004fba:	0785                	addi	a5,a5,1
    if(*s == '/')
    80004fbc:	02f00693          	li	a3,47
    80004fc0:	a029                	j	80004fca <exec+0x324>
  for(last=s=path; *s; s++)
    80004fc2:	0785                	addi	a5,a5,1
    80004fc4:	fff7c703          	lbu	a4,-1(a5)
    80004fc8:	c711                	beqz	a4,80004fd4 <exec+0x32e>
    if(*s == '/')
    80004fca:	fed71ce3          	bne	a4,a3,80004fc2 <exec+0x31c>
      last = s+1;
    80004fce:	def43823          	sd	a5,-528(s0)
    80004fd2:	bfc5                	j	80004fc2 <exec+0x31c>
  safestrcpy(p->name, last, sizeof(p->name));
    80004fd4:	4641                	li	a2,16
    80004fd6:	df043583          	ld	a1,-528(s0)
    80004fda:	158a8513          	addi	a0,s5,344
    80004fde:	ffffc097          	auipc	ra,0xffffc
    80004fe2:	eae080e7          	jalr	-338(ra) # 80000e8c <safestrcpy>
  oldpagetable = p->pagetable;
    80004fe6:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80004fea:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80004fee:	054ab423          	sd	s4,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80004ff2:	058ab783          	ld	a5,88(s5)
    80004ff6:	e6843703          	ld	a4,-408(s0)
    80004ffa:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004ffc:	058ab783          	ld	a5,88(s5)
    80005000:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80005004:	85ea                	mv	a1,s10
    80005006:	ffffd097          	auipc	ra,0xffffd
    8000500a:	bc2080e7          	jalr	-1086(ra) # 80001bc8 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    8000500e:	0004851b          	sext.w	a0,s1
    80005012:	79fe                	ld	s3,504(sp)
    80005014:	7a5e                	ld	s4,496(sp)
    80005016:	7abe                	ld	s5,488(sp)
    80005018:	7b1e                	ld	s6,480(sp)
    8000501a:	6bfe                	ld	s7,472(sp)
    8000501c:	6c5e                	ld	s8,464(sp)
    8000501e:	6cbe                	ld	s9,456(sp)
    80005020:	6d1e                	ld	s10,448(sp)
    80005022:	7dfa                	ld	s11,440(sp)
    80005024:	bb01                	j	80004d34 <exec+0x8e>
    80005026:	7b1e                	ld	s6,480(sp)
    80005028:	b9dd                	j	80004d1e <exec+0x78>
    8000502a:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    8000502e:	df843583          	ld	a1,-520(s0)
    80005032:	855a                	mv	a0,s6
    80005034:	ffffd097          	auipc	ra,0xffffd
    80005038:	b94080e7          	jalr	-1132(ra) # 80001bc8 <proc_freepagetable>
  if(ip){
    8000503c:	79fe                	ld	s3,504(sp)
    8000503e:	7abe                	ld	s5,488(sp)
    80005040:	7b1e                	ld	s6,480(sp)
    80005042:	6bfe                	ld	s7,472(sp)
    80005044:	6c5e                	ld	s8,464(sp)
    80005046:	6cbe                	ld	s9,456(sp)
    80005048:	6d1e                	ld	s10,448(sp)
    8000504a:	7dfa                	ld	s11,440(sp)
    8000504c:	b9c9                	j	80004d1e <exec+0x78>
    8000504e:	df243c23          	sd	s2,-520(s0)
    80005052:	bff1                	j	8000502e <exec+0x388>
    80005054:	df243c23          	sd	s2,-520(s0)
    80005058:	bfd9                	j	8000502e <exec+0x388>
    8000505a:	df243c23          	sd	s2,-520(s0)
    8000505e:	bfc1                	j	8000502e <exec+0x388>
    80005060:	df243c23          	sd	s2,-520(s0)
    80005064:	b7e9                	j	8000502e <exec+0x388>
  sz = sz1;
    80005066:	89d2                	mv	s3,s4
    80005068:	b585                	j	80004ec8 <exec+0x222>
    8000506a:	89d2                	mv	s3,s4
    8000506c:	bdb1                	j	80004ec8 <exec+0x222>

000000008000506e <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    8000506e:	7179                	addi	sp,sp,-48
    80005070:	f406                	sd	ra,40(sp)
    80005072:	f022                	sd	s0,32(sp)
    80005074:	ec26                	sd	s1,24(sp)
    80005076:	e84a                	sd	s2,16(sp)
    80005078:	1800                	addi	s0,sp,48
    8000507a:	892e                	mv	s2,a1
    8000507c:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    8000507e:	fdc40593          	addi	a1,s0,-36
    80005082:	ffffe097          	auipc	ra,0xffffe
    80005086:	b04080e7          	jalr	-1276(ra) # 80002b86 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    8000508a:	fdc42703          	lw	a4,-36(s0)
    8000508e:	47bd                	li	a5,15
    80005090:	02e7eb63          	bltu	a5,a4,800050c6 <argfd+0x58>
    80005094:	ffffd097          	auipc	ra,0xffffd
    80005098:	9d4080e7          	jalr	-1580(ra) # 80001a68 <myproc>
    8000509c:	fdc42703          	lw	a4,-36(s0)
    800050a0:	01a70793          	addi	a5,a4,26
    800050a4:	078e                	slli	a5,a5,0x3
    800050a6:	953e                	add	a0,a0,a5
    800050a8:	611c                	ld	a5,0(a0)
    800050aa:	c385                	beqz	a5,800050ca <argfd+0x5c>
    return -1;
  if(pfd)
    800050ac:	00090463          	beqz	s2,800050b4 <argfd+0x46>
    *pfd = fd;
    800050b0:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    800050b4:	4501                	li	a0,0
  if(pf)
    800050b6:	c091                	beqz	s1,800050ba <argfd+0x4c>
    *pf = f;
    800050b8:	e09c                	sd	a5,0(s1)
}
    800050ba:	70a2                	ld	ra,40(sp)
    800050bc:	7402                	ld	s0,32(sp)
    800050be:	64e2                	ld	s1,24(sp)
    800050c0:	6942                	ld	s2,16(sp)
    800050c2:	6145                	addi	sp,sp,48
    800050c4:	8082                	ret
    return -1;
    800050c6:	557d                	li	a0,-1
    800050c8:	bfcd                	j	800050ba <argfd+0x4c>
    800050ca:	557d                	li	a0,-1
    800050cc:	b7fd                	j	800050ba <argfd+0x4c>

00000000800050ce <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800050ce:	1101                	addi	sp,sp,-32
    800050d0:	ec06                	sd	ra,24(sp)
    800050d2:	e822                	sd	s0,16(sp)
    800050d4:	e426                	sd	s1,8(sp)
    800050d6:	1000                	addi	s0,sp,32
    800050d8:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800050da:	ffffd097          	auipc	ra,0xffffd
    800050de:	98e080e7          	jalr	-1650(ra) # 80001a68 <myproc>
    800050e2:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    800050e4:	0d050793          	addi	a5,a0,208
    800050e8:	4501                	li	a0,0
    800050ea:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    800050ec:	6398                	ld	a4,0(a5)
    800050ee:	cb19                	beqz	a4,80005104 <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    800050f0:	2505                	addiw	a0,a0,1
    800050f2:	07a1                	addi	a5,a5,8
    800050f4:	fed51ce3          	bne	a0,a3,800050ec <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800050f8:	557d                	li	a0,-1
}
    800050fa:	60e2                	ld	ra,24(sp)
    800050fc:	6442                	ld	s0,16(sp)
    800050fe:	64a2                	ld	s1,8(sp)
    80005100:	6105                	addi	sp,sp,32
    80005102:	8082                	ret
      p->ofile[fd] = f;
    80005104:	01a50793          	addi	a5,a0,26
    80005108:	078e                	slli	a5,a5,0x3
    8000510a:	963e                	add	a2,a2,a5
    8000510c:	e204                	sd	s1,0(a2)
      return fd;
    8000510e:	b7f5                	j	800050fa <fdalloc+0x2c>

0000000080005110 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80005110:	715d                	addi	sp,sp,-80
    80005112:	e486                	sd	ra,72(sp)
    80005114:	e0a2                	sd	s0,64(sp)
    80005116:	fc26                	sd	s1,56(sp)
    80005118:	f84a                	sd	s2,48(sp)
    8000511a:	f44e                	sd	s3,40(sp)
    8000511c:	ec56                	sd	s5,24(sp)
    8000511e:	e85a                	sd	s6,16(sp)
    80005120:	0880                	addi	s0,sp,80
    80005122:	8b2e                	mv	s6,a1
    80005124:	89b2                	mv	s3,a2
    80005126:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80005128:	fb040593          	addi	a1,s0,-80
    8000512c:	fffff097          	auipc	ra,0xfffff
    80005130:	db8080e7          	jalr	-584(ra) # 80003ee4 <nameiparent>
    80005134:	84aa                	mv	s1,a0
    80005136:	14050e63          	beqz	a0,80005292 <create+0x182>
    return 0;

  ilock(dp);
    8000513a:	ffffe097          	auipc	ra,0xffffe
    8000513e:	5a8080e7          	jalr	1448(ra) # 800036e2 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80005142:	4601                	li	a2,0
    80005144:	fb040593          	addi	a1,s0,-80
    80005148:	8526                	mv	a0,s1
    8000514a:	fffff097          	auipc	ra,0xfffff
    8000514e:	a94080e7          	jalr	-1388(ra) # 80003bde <dirlookup>
    80005152:	8aaa                	mv	s5,a0
    80005154:	c539                	beqz	a0,800051a2 <create+0x92>
    iunlockput(dp);
    80005156:	8526                	mv	a0,s1
    80005158:	ffffe097          	auipc	ra,0xffffe
    8000515c:	7f0080e7          	jalr	2032(ra) # 80003948 <iunlockput>
    ilock(ip);
    80005160:	8556                	mv	a0,s5
    80005162:	ffffe097          	auipc	ra,0xffffe
    80005166:	580080e7          	jalr	1408(ra) # 800036e2 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    8000516a:	4789                	li	a5,2
    8000516c:	02fb1463          	bne	s6,a5,80005194 <create+0x84>
    80005170:	044ad783          	lhu	a5,68(s5)
    80005174:	37f9                	addiw	a5,a5,-2
    80005176:	17c2                	slli	a5,a5,0x30
    80005178:	93c1                	srli	a5,a5,0x30
    8000517a:	4705                	li	a4,1
    8000517c:	00f76c63          	bltu	a4,a5,80005194 <create+0x84>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80005180:	8556                	mv	a0,s5
    80005182:	60a6                	ld	ra,72(sp)
    80005184:	6406                	ld	s0,64(sp)
    80005186:	74e2                	ld	s1,56(sp)
    80005188:	7942                	ld	s2,48(sp)
    8000518a:	79a2                	ld	s3,40(sp)
    8000518c:	6ae2                	ld	s5,24(sp)
    8000518e:	6b42                	ld	s6,16(sp)
    80005190:	6161                	addi	sp,sp,80
    80005192:	8082                	ret
    iunlockput(ip);
    80005194:	8556                	mv	a0,s5
    80005196:	ffffe097          	auipc	ra,0xffffe
    8000519a:	7b2080e7          	jalr	1970(ra) # 80003948 <iunlockput>
    return 0;
    8000519e:	4a81                	li	s5,0
    800051a0:	b7c5                	j	80005180 <create+0x70>
    800051a2:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    800051a4:	85da                	mv	a1,s6
    800051a6:	4088                	lw	a0,0(s1)
    800051a8:	ffffe097          	auipc	ra,0xffffe
    800051ac:	396080e7          	jalr	918(ra) # 8000353e <ialloc>
    800051b0:	8a2a                	mv	s4,a0
    800051b2:	c531                	beqz	a0,800051fe <create+0xee>
  ilock(ip);
    800051b4:	ffffe097          	auipc	ra,0xffffe
    800051b8:	52e080e7          	jalr	1326(ra) # 800036e2 <ilock>
  ip->major = major;
    800051bc:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    800051c0:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    800051c4:	4905                	li	s2,1
    800051c6:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    800051ca:	8552                	mv	a0,s4
    800051cc:	ffffe097          	auipc	ra,0xffffe
    800051d0:	44a080e7          	jalr	1098(ra) # 80003616 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    800051d4:	032b0d63          	beq	s6,s2,8000520e <create+0xfe>
  if(dirlink(dp, name, ip->inum) < 0)
    800051d8:	004a2603          	lw	a2,4(s4)
    800051dc:	fb040593          	addi	a1,s0,-80
    800051e0:	8526                	mv	a0,s1
    800051e2:	fffff097          	auipc	ra,0xfffff
    800051e6:	c22080e7          	jalr	-990(ra) # 80003e04 <dirlink>
    800051ea:	08054163          	bltz	a0,8000526c <create+0x15c>
  iunlockput(dp);
    800051ee:	8526                	mv	a0,s1
    800051f0:	ffffe097          	auipc	ra,0xffffe
    800051f4:	758080e7          	jalr	1880(ra) # 80003948 <iunlockput>
  return ip;
    800051f8:	8ad2                	mv	s5,s4
    800051fa:	7a02                	ld	s4,32(sp)
    800051fc:	b751                	j	80005180 <create+0x70>
    iunlockput(dp);
    800051fe:	8526                	mv	a0,s1
    80005200:	ffffe097          	auipc	ra,0xffffe
    80005204:	748080e7          	jalr	1864(ra) # 80003948 <iunlockput>
    return 0;
    80005208:	8ad2                	mv	s5,s4
    8000520a:	7a02                	ld	s4,32(sp)
    8000520c:	bf95                	j	80005180 <create+0x70>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    8000520e:	004a2603          	lw	a2,4(s4)
    80005212:	00003597          	auipc	a1,0x3
    80005216:	3c658593          	addi	a1,a1,966 # 800085d8 <etext+0x5d8>
    8000521a:	8552                	mv	a0,s4
    8000521c:	fffff097          	auipc	ra,0xfffff
    80005220:	be8080e7          	jalr	-1048(ra) # 80003e04 <dirlink>
    80005224:	04054463          	bltz	a0,8000526c <create+0x15c>
    80005228:	40d0                	lw	a2,4(s1)
    8000522a:	00003597          	auipc	a1,0x3
    8000522e:	3b658593          	addi	a1,a1,950 # 800085e0 <etext+0x5e0>
    80005232:	8552                	mv	a0,s4
    80005234:	fffff097          	auipc	ra,0xfffff
    80005238:	bd0080e7          	jalr	-1072(ra) # 80003e04 <dirlink>
    8000523c:	02054863          	bltz	a0,8000526c <create+0x15c>
  if(dirlink(dp, name, ip->inum) < 0)
    80005240:	004a2603          	lw	a2,4(s4)
    80005244:	fb040593          	addi	a1,s0,-80
    80005248:	8526                	mv	a0,s1
    8000524a:	fffff097          	auipc	ra,0xfffff
    8000524e:	bba080e7          	jalr	-1094(ra) # 80003e04 <dirlink>
    80005252:	00054d63          	bltz	a0,8000526c <create+0x15c>
    dp->nlink++;  // for ".."
    80005256:	04a4d783          	lhu	a5,74(s1)
    8000525a:	2785                	addiw	a5,a5,1
    8000525c:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005260:	8526                	mv	a0,s1
    80005262:	ffffe097          	auipc	ra,0xffffe
    80005266:	3b4080e7          	jalr	948(ra) # 80003616 <iupdate>
    8000526a:	b751                	j	800051ee <create+0xde>
  ip->nlink = 0;
    8000526c:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80005270:	8552                	mv	a0,s4
    80005272:	ffffe097          	auipc	ra,0xffffe
    80005276:	3a4080e7          	jalr	932(ra) # 80003616 <iupdate>
  iunlockput(ip);
    8000527a:	8552                	mv	a0,s4
    8000527c:	ffffe097          	auipc	ra,0xffffe
    80005280:	6cc080e7          	jalr	1740(ra) # 80003948 <iunlockput>
  iunlockput(dp);
    80005284:	8526                	mv	a0,s1
    80005286:	ffffe097          	auipc	ra,0xffffe
    8000528a:	6c2080e7          	jalr	1730(ra) # 80003948 <iunlockput>
  return 0;
    8000528e:	7a02                	ld	s4,32(sp)
    80005290:	bdc5                	j	80005180 <create+0x70>
    return 0;
    80005292:	8aaa                	mv	s5,a0
    80005294:	b5f5                	j	80005180 <create+0x70>

0000000080005296 <sys_dup>:
{
    80005296:	7179                	addi	sp,sp,-48
    80005298:	f406                	sd	ra,40(sp)
    8000529a:	f022                	sd	s0,32(sp)
    8000529c:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    8000529e:	fd840613          	addi	a2,s0,-40
    800052a2:	4581                	li	a1,0
    800052a4:	4501                	li	a0,0
    800052a6:	00000097          	auipc	ra,0x0
    800052aa:	dc8080e7          	jalr	-568(ra) # 8000506e <argfd>
    return -1;
    800052ae:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    800052b0:	02054763          	bltz	a0,800052de <sys_dup+0x48>
    800052b4:	ec26                	sd	s1,24(sp)
    800052b6:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    800052b8:	fd843903          	ld	s2,-40(s0)
    800052bc:	854a                	mv	a0,s2
    800052be:	00000097          	auipc	ra,0x0
    800052c2:	e10080e7          	jalr	-496(ra) # 800050ce <fdalloc>
    800052c6:	84aa                	mv	s1,a0
    return -1;
    800052c8:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    800052ca:	00054f63          	bltz	a0,800052e8 <sys_dup+0x52>
  filedup(f);
    800052ce:	854a                	mv	a0,s2
    800052d0:	fffff097          	auipc	ra,0xfffff
    800052d4:	27a080e7          	jalr	634(ra) # 8000454a <filedup>
  return fd;
    800052d8:	87a6                	mv	a5,s1
    800052da:	64e2                	ld	s1,24(sp)
    800052dc:	6942                	ld	s2,16(sp)
}
    800052de:	853e                	mv	a0,a5
    800052e0:	70a2                	ld	ra,40(sp)
    800052e2:	7402                	ld	s0,32(sp)
    800052e4:	6145                	addi	sp,sp,48
    800052e6:	8082                	ret
    800052e8:	64e2                	ld	s1,24(sp)
    800052ea:	6942                	ld	s2,16(sp)
    800052ec:	bfcd                	j	800052de <sys_dup+0x48>

00000000800052ee <sys_read>:
{
    800052ee:	7179                	addi	sp,sp,-48
    800052f0:	f406                	sd	ra,40(sp)
    800052f2:	f022                	sd	s0,32(sp)
    800052f4:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800052f6:	fd840593          	addi	a1,s0,-40
    800052fa:	4505                	li	a0,1
    800052fc:	ffffe097          	auipc	ra,0xffffe
    80005300:	8aa080e7          	jalr	-1878(ra) # 80002ba6 <argaddr>
  argint(2, &n);
    80005304:	fe440593          	addi	a1,s0,-28
    80005308:	4509                	li	a0,2
    8000530a:	ffffe097          	auipc	ra,0xffffe
    8000530e:	87c080e7          	jalr	-1924(ra) # 80002b86 <argint>
  if(argfd(0, 0, &f) < 0)
    80005312:	fe840613          	addi	a2,s0,-24
    80005316:	4581                	li	a1,0
    80005318:	4501                	li	a0,0
    8000531a:	00000097          	auipc	ra,0x0
    8000531e:	d54080e7          	jalr	-684(ra) # 8000506e <argfd>
    80005322:	87aa                	mv	a5,a0
    return -1;
    80005324:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005326:	0007cc63          	bltz	a5,8000533e <sys_read+0x50>
  return fileread(f, p, n);
    8000532a:	fe442603          	lw	a2,-28(s0)
    8000532e:	fd843583          	ld	a1,-40(s0)
    80005332:	fe843503          	ld	a0,-24(s0)
    80005336:	fffff097          	auipc	ra,0xfffff
    8000533a:	3ba080e7          	jalr	954(ra) # 800046f0 <fileread>
}
    8000533e:	70a2                	ld	ra,40(sp)
    80005340:	7402                	ld	s0,32(sp)
    80005342:	6145                	addi	sp,sp,48
    80005344:	8082                	ret

0000000080005346 <sys_write>:
{
    80005346:	7179                	addi	sp,sp,-48
    80005348:	f406                	sd	ra,40(sp)
    8000534a:	f022                	sd	s0,32(sp)
    8000534c:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000534e:	fd840593          	addi	a1,s0,-40
    80005352:	4505                	li	a0,1
    80005354:	ffffe097          	auipc	ra,0xffffe
    80005358:	852080e7          	jalr	-1966(ra) # 80002ba6 <argaddr>
  argint(2, &n);
    8000535c:	fe440593          	addi	a1,s0,-28
    80005360:	4509                	li	a0,2
    80005362:	ffffe097          	auipc	ra,0xffffe
    80005366:	824080e7          	jalr	-2012(ra) # 80002b86 <argint>
  if(argfd(0, 0, &f) < 0)
    8000536a:	fe840613          	addi	a2,s0,-24
    8000536e:	4581                	li	a1,0
    80005370:	4501                	li	a0,0
    80005372:	00000097          	auipc	ra,0x0
    80005376:	cfc080e7          	jalr	-772(ra) # 8000506e <argfd>
    8000537a:	87aa                	mv	a5,a0
    return -1;
    8000537c:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000537e:	0007cc63          	bltz	a5,80005396 <sys_write+0x50>
  return filewrite(f, p, n);
    80005382:	fe442603          	lw	a2,-28(s0)
    80005386:	fd843583          	ld	a1,-40(s0)
    8000538a:	fe843503          	ld	a0,-24(s0)
    8000538e:	fffff097          	auipc	ra,0xfffff
    80005392:	434080e7          	jalr	1076(ra) # 800047c2 <filewrite>
}
    80005396:	70a2                	ld	ra,40(sp)
    80005398:	7402                	ld	s0,32(sp)
    8000539a:	6145                	addi	sp,sp,48
    8000539c:	8082                	ret

000000008000539e <sys_close>:
{
    8000539e:	1101                	addi	sp,sp,-32
    800053a0:	ec06                	sd	ra,24(sp)
    800053a2:	e822                	sd	s0,16(sp)
    800053a4:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    800053a6:	fe040613          	addi	a2,s0,-32
    800053aa:	fec40593          	addi	a1,s0,-20
    800053ae:	4501                	li	a0,0
    800053b0:	00000097          	auipc	ra,0x0
    800053b4:	cbe080e7          	jalr	-834(ra) # 8000506e <argfd>
    return -1;
    800053b8:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    800053ba:	02054463          	bltz	a0,800053e2 <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    800053be:	ffffc097          	auipc	ra,0xffffc
    800053c2:	6aa080e7          	jalr	1706(ra) # 80001a68 <myproc>
    800053c6:	fec42783          	lw	a5,-20(s0)
    800053ca:	07e9                	addi	a5,a5,26
    800053cc:	078e                	slli	a5,a5,0x3
    800053ce:	953e                	add	a0,a0,a5
    800053d0:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800053d4:	fe043503          	ld	a0,-32(s0)
    800053d8:	fffff097          	auipc	ra,0xfffff
    800053dc:	1c4080e7          	jalr	452(ra) # 8000459c <fileclose>
  return 0;
    800053e0:	4781                	li	a5,0
}
    800053e2:	853e                	mv	a0,a5
    800053e4:	60e2                	ld	ra,24(sp)
    800053e6:	6442                	ld	s0,16(sp)
    800053e8:	6105                	addi	sp,sp,32
    800053ea:	8082                	ret

00000000800053ec <sys_fstat>:
{
    800053ec:	1101                	addi	sp,sp,-32
    800053ee:	ec06                	sd	ra,24(sp)
    800053f0:	e822                	sd	s0,16(sp)
    800053f2:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800053f4:	fe040593          	addi	a1,s0,-32
    800053f8:	4505                	li	a0,1
    800053fa:	ffffd097          	auipc	ra,0xffffd
    800053fe:	7ac080e7          	jalr	1964(ra) # 80002ba6 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80005402:	fe840613          	addi	a2,s0,-24
    80005406:	4581                	li	a1,0
    80005408:	4501                	li	a0,0
    8000540a:	00000097          	auipc	ra,0x0
    8000540e:	c64080e7          	jalr	-924(ra) # 8000506e <argfd>
    80005412:	87aa                	mv	a5,a0
    return -1;
    80005414:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005416:	0007ca63          	bltz	a5,8000542a <sys_fstat+0x3e>
  return filestat(f, st);
    8000541a:	fe043583          	ld	a1,-32(s0)
    8000541e:	fe843503          	ld	a0,-24(s0)
    80005422:	fffff097          	auipc	ra,0xfffff
    80005426:	258080e7          	jalr	600(ra) # 8000467a <filestat>
}
    8000542a:	60e2                	ld	ra,24(sp)
    8000542c:	6442                	ld	s0,16(sp)
    8000542e:	6105                	addi	sp,sp,32
    80005430:	8082                	ret

0000000080005432 <sys_link>:
{
    80005432:	7169                	addi	sp,sp,-304
    80005434:	f606                	sd	ra,296(sp)
    80005436:	f222                	sd	s0,288(sp)
    80005438:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000543a:	08000613          	li	a2,128
    8000543e:	ed040593          	addi	a1,s0,-304
    80005442:	4501                	li	a0,0
    80005444:	ffffd097          	auipc	ra,0xffffd
    80005448:	782080e7          	jalr	1922(ra) # 80002bc6 <argstr>
    return -1;
    8000544c:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000544e:	12054663          	bltz	a0,8000557a <sys_link+0x148>
    80005452:	08000613          	li	a2,128
    80005456:	f5040593          	addi	a1,s0,-176
    8000545a:	4505                	li	a0,1
    8000545c:	ffffd097          	auipc	ra,0xffffd
    80005460:	76a080e7          	jalr	1898(ra) # 80002bc6 <argstr>
    return -1;
    80005464:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005466:	10054a63          	bltz	a0,8000557a <sys_link+0x148>
    8000546a:	ee26                	sd	s1,280(sp)
  begin_op();
    8000546c:	fffff097          	auipc	ra,0xfffff
    80005470:	c60080e7          	jalr	-928(ra) # 800040cc <begin_op>
  if((ip = namei(old)) == 0){
    80005474:	ed040513          	addi	a0,s0,-304
    80005478:	fffff097          	auipc	ra,0xfffff
    8000547c:	a4e080e7          	jalr	-1458(ra) # 80003ec6 <namei>
    80005480:	84aa                	mv	s1,a0
    80005482:	c949                	beqz	a0,80005514 <sys_link+0xe2>
  ilock(ip);
    80005484:	ffffe097          	auipc	ra,0xffffe
    80005488:	25e080e7          	jalr	606(ra) # 800036e2 <ilock>
  if(ip->type == T_DIR){
    8000548c:	04449703          	lh	a4,68(s1)
    80005490:	4785                	li	a5,1
    80005492:	08f70863          	beq	a4,a5,80005522 <sys_link+0xf0>
    80005496:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005498:	04a4d783          	lhu	a5,74(s1)
    8000549c:	2785                	addiw	a5,a5,1
    8000549e:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800054a2:	8526                	mv	a0,s1
    800054a4:	ffffe097          	auipc	ra,0xffffe
    800054a8:	172080e7          	jalr	370(ra) # 80003616 <iupdate>
  iunlock(ip);
    800054ac:	8526                	mv	a0,s1
    800054ae:	ffffe097          	auipc	ra,0xffffe
    800054b2:	2fa080e7          	jalr	762(ra) # 800037a8 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    800054b6:	fd040593          	addi	a1,s0,-48
    800054ba:	f5040513          	addi	a0,s0,-176
    800054be:	fffff097          	auipc	ra,0xfffff
    800054c2:	a26080e7          	jalr	-1498(ra) # 80003ee4 <nameiparent>
    800054c6:	892a                	mv	s2,a0
    800054c8:	cd35                	beqz	a0,80005544 <sys_link+0x112>
  ilock(dp);
    800054ca:	ffffe097          	auipc	ra,0xffffe
    800054ce:	218080e7          	jalr	536(ra) # 800036e2 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800054d2:	00092703          	lw	a4,0(s2)
    800054d6:	409c                	lw	a5,0(s1)
    800054d8:	06f71163          	bne	a4,a5,8000553a <sys_link+0x108>
    800054dc:	40d0                	lw	a2,4(s1)
    800054de:	fd040593          	addi	a1,s0,-48
    800054e2:	854a                	mv	a0,s2
    800054e4:	fffff097          	auipc	ra,0xfffff
    800054e8:	920080e7          	jalr	-1760(ra) # 80003e04 <dirlink>
    800054ec:	04054763          	bltz	a0,8000553a <sys_link+0x108>
  iunlockput(dp);
    800054f0:	854a                	mv	a0,s2
    800054f2:	ffffe097          	auipc	ra,0xffffe
    800054f6:	456080e7          	jalr	1110(ra) # 80003948 <iunlockput>
  iput(ip);
    800054fa:	8526                	mv	a0,s1
    800054fc:	ffffe097          	auipc	ra,0xffffe
    80005500:	3a4080e7          	jalr	932(ra) # 800038a0 <iput>
  end_op();
    80005504:	fffff097          	auipc	ra,0xfffff
    80005508:	c42080e7          	jalr	-958(ra) # 80004146 <end_op>
  return 0;
    8000550c:	4781                	li	a5,0
    8000550e:	64f2                	ld	s1,280(sp)
    80005510:	6952                	ld	s2,272(sp)
    80005512:	a0a5                	j	8000557a <sys_link+0x148>
    end_op();
    80005514:	fffff097          	auipc	ra,0xfffff
    80005518:	c32080e7          	jalr	-974(ra) # 80004146 <end_op>
    return -1;
    8000551c:	57fd                	li	a5,-1
    8000551e:	64f2                	ld	s1,280(sp)
    80005520:	a8a9                	j	8000557a <sys_link+0x148>
    iunlockput(ip);
    80005522:	8526                	mv	a0,s1
    80005524:	ffffe097          	auipc	ra,0xffffe
    80005528:	424080e7          	jalr	1060(ra) # 80003948 <iunlockput>
    end_op();
    8000552c:	fffff097          	auipc	ra,0xfffff
    80005530:	c1a080e7          	jalr	-998(ra) # 80004146 <end_op>
    return -1;
    80005534:	57fd                	li	a5,-1
    80005536:	64f2                	ld	s1,280(sp)
    80005538:	a089                	j	8000557a <sys_link+0x148>
    iunlockput(dp);
    8000553a:	854a                	mv	a0,s2
    8000553c:	ffffe097          	auipc	ra,0xffffe
    80005540:	40c080e7          	jalr	1036(ra) # 80003948 <iunlockput>
  ilock(ip);
    80005544:	8526                	mv	a0,s1
    80005546:	ffffe097          	auipc	ra,0xffffe
    8000554a:	19c080e7          	jalr	412(ra) # 800036e2 <ilock>
  ip->nlink--;
    8000554e:	04a4d783          	lhu	a5,74(s1)
    80005552:	37fd                	addiw	a5,a5,-1
    80005554:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005558:	8526                	mv	a0,s1
    8000555a:	ffffe097          	auipc	ra,0xffffe
    8000555e:	0bc080e7          	jalr	188(ra) # 80003616 <iupdate>
  iunlockput(ip);
    80005562:	8526                	mv	a0,s1
    80005564:	ffffe097          	auipc	ra,0xffffe
    80005568:	3e4080e7          	jalr	996(ra) # 80003948 <iunlockput>
  end_op();
    8000556c:	fffff097          	auipc	ra,0xfffff
    80005570:	bda080e7          	jalr	-1062(ra) # 80004146 <end_op>
  return -1;
    80005574:	57fd                	li	a5,-1
    80005576:	64f2                	ld	s1,280(sp)
    80005578:	6952                	ld	s2,272(sp)
}
    8000557a:	853e                	mv	a0,a5
    8000557c:	70b2                	ld	ra,296(sp)
    8000557e:	7412                	ld	s0,288(sp)
    80005580:	6155                	addi	sp,sp,304
    80005582:	8082                	ret

0000000080005584 <sys_unlink>:
{
    80005584:	7111                	addi	sp,sp,-256
    80005586:	fd86                	sd	ra,248(sp)
    80005588:	f9a2                	sd	s0,240(sp)
    8000558a:	0200                	addi	s0,sp,256
  if(argstr(0, path, MAXPATH) < 0)
    8000558c:	08000613          	li	a2,128
    80005590:	f2040593          	addi	a1,s0,-224
    80005594:	4501                	li	a0,0
    80005596:	ffffd097          	auipc	ra,0xffffd
    8000559a:	630080e7          	jalr	1584(ra) # 80002bc6 <argstr>
    8000559e:	1c054063          	bltz	a0,8000575e <sys_unlink+0x1da>
    800055a2:	f5a6                	sd	s1,232(sp)
  begin_op();
    800055a4:	fffff097          	auipc	ra,0xfffff
    800055a8:	b28080e7          	jalr	-1240(ra) # 800040cc <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    800055ac:	fa040593          	addi	a1,s0,-96
    800055b0:	f2040513          	addi	a0,s0,-224
    800055b4:	fffff097          	auipc	ra,0xfffff
    800055b8:	930080e7          	jalr	-1744(ra) # 80003ee4 <nameiparent>
    800055bc:	84aa                	mv	s1,a0
    800055be:	c165                	beqz	a0,8000569e <sys_unlink+0x11a>
  ilock(dp);
    800055c0:	ffffe097          	auipc	ra,0xffffe
    800055c4:	122080e7          	jalr	290(ra) # 800036e2 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800055c8:	00003597          	auipc	a1,0x3
    800055cc:	01058593          	addi	a1,a1,16 # 800085d8 <etext+0x5d8>
    800055d0:	fa040513          	addi	a0,s0,-96
    800055d4:	ffffe097          	auipc	ra,0xffffe
    800055d8:	5f0080e7          	jalr	1520(ra) # 80003bc4 <namecmp>
    800055dc:	16050263          	beqz	a0,80005740 <sys_unlink+0x1bc>
    800055e0:	00003597          	auipc	a1,0x3
    800055e4:	00058593          	mv	a1,a1
    800055e8:	fa040513          	addi	a0,s0,-96
    800055ec:	ffffe097          	auipc	ra,0xffffe
    800055f0:	5d8080e7          	jalr	1496(ra) # 80003bc4 <namecmp>
    800055f4:	14050663          	beqz	a0,80005740 <sys_unlink+0x1bc>
    800055f8:	f1ca                	sd	s2,224(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    800055fa:	f1c40613          	addi	a2,s0,-228
    800055fe:	fa040593          	addi	a1,s0,-96
    80005602:	8526                	mv	a0,s1
    80005604:	ffffe097          	auipc	ra,0xffffe
    80005608:	5da080e7          	jalr	1498(ra) # 80003bde <dirlookup>
    8000560c:	892a                	mv	s2,a0
    8000560e:	12050863          	beqz	a0,8000573e <sys_unlink+0x1ba>
    80005612:	edce                	sd	s3,216(sp)
  ilock(ip);
    80005614:	ffffe097          	auipc	ra,0xffffe
    80005618:	0ce080e7          	jalr	206(ra) # 800036e2 <ilock>
  if(ip->nlink < 1)
    8000561c:	04a91783          	lh	a5,74(s2)
    80005620:	08f05663          	blez	a5,800056ac <sys_unlink+0x128>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005624:	04491703          	lh	a4,68(s2)
    80005628:	4785                	li	a5,1
    8000562a:	08f70b63          	beq	a4,a5,800056c0 <sys_unlink+0x13c>
  memset(&de, 0, sizeof(de));
    8000562e:	fb040993          	addi	s3,s0,-80
    80005632:	4641                	li	a2,16
    80005634:	4581                	li	a1,0
    80005636:	854e                	mv	a0,s3
    80005638:	ffffb097          	auipc	ra,0xffffb
    8000563c:	6fe080e7          	jalr	1790(ra) # 80000d36 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005640:	4741                	li	a4,16
    80005642:	f1c42683          	lw	a3,-228(s0)
    80005646:	864e                	mv	a2,s3
    80005648:	4581                	li	a1,0
    8000564a:	8526                	mv	a0,s1
    8000564c:	ffffe097          	auipc	ra,0xffffe
    80005650:	458080e7          	jalr	1112(ra) # 80003aa4 <writei>
    80005654:	47c1                	li	a5,16
    80005656:	0af51f63          	bne	a0,a5,80005714 <sys_unlink+0x190>
  if(ip->type == T_DIR){
    8000565a:	04491703          	lh	a4,68(s2)
    8000565e:	4785                	li	a5,1
    80005660:	0cf70463          	beq	a4,a5,80005728 <sys_unlink+0x1a4>
  iunlockput(dp);
    80005664:	8526                	mv	a0,s1
    80005666:	ffffe097          	auipc	ra,0xffffe
    8000566a:	2e2080e7          	jalr	738(ra) # 80003948 <iunlockput>
  ip->nlink--;
    8000566e:	04a95783          	lhu	a5,74(s2)
    80005672:	37fd                	addiw	a5,a5,-1
    80005674:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005678:	854a                	mv	a0,s2
    8000567a:	ffffe097          	auipc	ra,0xffffe
    8000567e:	f9c080e7          	jalr	-100(ra) # 80003616 <iupdate>
  iunlockput(ip);
    80005682:	854a                	mv	a0,s2
    80005684:	ffffe097          	auipc	ra,0xffffe
    80005688:	2c4080e7          	jalr	708(ra) # 80003948 <iunlockput>
  end_op();
    8000568c:	fffff097          	auipc	ra,0xfffff
    80005690:	aba080e7          	jalr	-1350(ra) # 80004146 <end_op>
  return 0;
    80005694:	4501                	li	a0,0
    80005696:	74ae                	ld	s1,232(sp)
    80005698:	790e                	ld	s2,224(sp)
    8000569a:	69ee                	ld	s3,216(sp)
    8000569c:	a86d                	j	80005756 <sys_unlink+0x1d2>
    end_op();
    8000569e:	fffff097          	auipc	ra,0xfffff
    800056a2:	aa8080e7          	jalr	-1368(ra) # 80004146 <end_op>
    return -1;
    800056a6:	557d                	li	a0,-1
    800056a8:	74ae                	ld	s1,232(sp)
    800056aa:	a075                	j	80005756 <sys_unlink+0x1d2>
    800056ac:	e9d2                	sd	s4,208(sp)
    800056ae:	e5d6                	sd	s5,200(sp)
    panic("unlink: nlink < 1");
    800056b0:	00003517          	auipc	a0,0x3
    800056b4:	f3850513          	addi	a0,a0,-200 # 800085e8 <etext+0x5e8>
    800056b8:	ffffb097          	auipc	ra,0xffffb
    800056bc:	ea8080e7          	jalr	-344(ra) # 80000560 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800056c0:	04c92703          	lw	a4,76(s2)
    800056c4:	02000793          	li	a5,32
    800056c8:	f6e7f3e3          	bgeu	a5,a4,8000562e <sys_unlink+0xaa>
    800056cc:	e9d2                	sd	s4,208(sp)
    800056ce:	e5d6                	sd	s5,200(sp)
    800056d0:	89be                	mv	s3,a5
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800056d2:	f0840a93          	addi	s5,s0,-248
    800056d6:	4a41                	li	s4,16
    800056d8:	8752                	mv	a4,s4
    800056da:	86ce                	mv	a3,s3
    800056dc:	8656                	mv	a2,s5
    800056de:	4581                	li	a1,0
    800056e0:	854a                	mv	a0,s2
    800056e2:	ffffe097          	auipc	ra,0xffffe
    800056e6:	2bc080e7          	jalr	700(ra) # 8000399e <readi>
    800056ea:	01451d63          	bne	a0,s4,80005704 <sys_unlink+0x180>
    if(de.inum != 0)
    800056ee:	f0845783          	lhu	a5,-248(s0)
    800056f2:	eba5                	bnez	a5,80005762 <sys_unlink+0x1de>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800056f4:	29c1                	addiw	s3,s3,16
    800056f6:	04c92783          	lw	a5,76(s2)
    800056fa:	fcf9efe3          	bltu	s3,a5,800056d8 <sys_unlink+0x154>
    800056fe:	6a4e                	ld	s4,208(sp)
    80005700:	6aae                	ld	s5,200(sp)
    80005702:	b735                	j	8000562e <sys_unlink+0xaa>
      panic("isdirempty: readi");
    80005704:	00003517          	auipc	a0,0x3
    80005708:	efc50513          	addi	a0,a0,-260 # 80008600 <etext+0x600>
    8000570c:	ffffb097          	auipc	ra,0xffffb
    80005710:	e54080e7          	jalr	-428(ra) # 80000560 <panic>
    80005714:	e9d2                	sd	s4,208(sp)
    80005716:	e5d6                	sd	s5,200(sp)
    panic("unlink: writei");
    80005718:	00003517          	auipc	a0,0x3
    8000571c:	f0050513          	addi	a0,a0,-256 # 80008618 <etext+0x618>
    80005720:	ffffb097          	auipc	ra,0xffffb
    80005724:	e40080e7          	jalr	-448(ra) # 80000560 <panic>
    dp->nlink--;
    80005728:	04a4d783          	lhu	a5,74(s1)
    8000572c:	37fd                	addiw	a5,a5,-1
    8000572e:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005732:	8526                	mv	a0,s1
    80005734:	ffffe097          	auipc	ra,0xffffe
    80005738:	ee2080e7          	jalr	-286(ra) # 80003616 <iupdate>
    8000573c:	b725                	j	80005664 <sys_unlink+0xe0>
    8000573e:	790e                	ld	s2,224(sp)
  iunlockput(dp);
    80005740:	8526                	mv	a0,s1
    80005742:	ffffe097          	auipc	ra,0xffffe
    80005746:	206080e7          	jalr	518(ra) # 80003948 <iunlockput>
  end_op();
    8000574a:	fffff097          	auipc	ra,0xfffff
    8000574e:	9fc080e7          	jalr	-1540(ra) # 80004146 <end_op>
  return -1;
    80005752:	557d                	li	a0,-1
    80005754:	74ae                	ld	s1,232(sp)
}
    80005756:	70ee                	ld	ra,248(sp)
    80005758:	744e                	ld	s0,240(sp)
    8000575a:	6111                	addi	sp,sp,256
    8000575c:	8082                	ret
    return -1;
    8000575e:	557d                	li	a0,-1
    80005760:	bfdd                	j	80005756 <sys_unlink+0x1d2>
    iunlockput(ip);
    80005762:	854a                	mv	a0,s2
    80005764:	ffffe097          	auipc	ra,0xffffe
    80005768:	1e4080e7          	jalr	484(ra) # 80003948 <iunlockput>
    goto bad;
    8000576c:	790e                	ld	s2,224(sp)
    8000576e:	69ee                	ld	s3,216(sp)
    80005770:	6a4e                	ld	s4,208(sp)
    80005772:	6aae                	ld	s5,200(sp)
    80005774:	b7f1                	j	80005740 <sys_unlink+0x1bc>

0000000080005776 <sys_open>:

uint64
sys_open(void)
{
    80005776:	7131                	addi	sp,sp,-192
    80005778:	fd06                	sd	ra,184(sp)
    8000577a:	f922                	sd	s0,176(sp)
    8000577c:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    8000577e:	f4c40593          	addi	a1,s0,-180
    80005782:	4505                	li	a0,1
    80005784:	ffffd097          	auipc	ra,0xffffd
    80005788:	402080e7          	jalr	1026(ra) # 80002b86 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000578c:	08000613          	li	a2,128
    80005790:	f5040593          	addi	a1,s0,-176
    80005794:	4501                	li	a0,0
    80005796:	ffffd097          	auipc	ra,0xffffd
    8000579a:	430080e7          	jalr	1072(ra) # 80002bc6 <argstr>
    8000579e:	87aa                	mv	a5,a0
    return -1;
    800057a0:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    800057a2:	0a07cf63          	bltz	a5,80005860 <sys_open+0xea>
    800057a6:	f526                	sd	s1,168(sp)

  begin_op();
    800057a8:	fffff097          	auipc	ra,0xfffff
    800057ac:	924080e7          	jalr	-1756(ra) # 800040cc <begin_op>

  if(omode & O_CREATE){
    800057b0:	f4c42783          	lw	a5,-180(s0)
    800057b4:	2007f793          	andi	a5,a5,512
    800057b8:	cfdd                	beqz	a5,80005876 <sys_open+0x100>
    ip = create(path, T_FILE, 0, 0);
    800057ba:	4681                	li	a3,0
    800057bc:	4601                	li	a2,0
    800057be:	4589                	li	a1,2
    800057c0:	f5040513          	addi	a0,s0,-176
    800057c4:	00000097          	auipc	ra,0x0
    800057c8:	94c080e7          	jalr	-1716(ra) # 80005110 <create>
    800057cc:	84aa                	mv	s1,a0
    if(ip == 0){
    800057ce:	cd49                	beqz	a0,80005868 <sys_open+0xf2>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    800057d0:	04449703          	lh	a4,68(s1)
    800057d4:	478d                	li	a5,3
    800057d6:	00f71763          	bne	a4,a5,800057e4 <sys_open+0x6e>
    800057da:	0464d703          	lhu	a4,70(s1)
    800057de:	47a5                	li	a5,9
    800057e0:	0ee7e263          	bltu	a5,a4,800058c4 <sys_open+0x14e>
    800057e4:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    800057e6:	fffff097          	auipc	ra,0xfffff
    800057ea:	cfa080e7          	jalr	-774(ra) # 800044e0 <filealloc>
    800057ee:	892a                	mv	s2,a0
    800057f0:	cd65                	beqz	a0,800058e8 <sys_open+0x172>
    800057f2:	ed4e                	sd	s3,152(sp)
    800057f4:	00000097          	auipc	ra,0x0
    800057f8:	8da080e7          	jalr	-1830(ra) # 800050ce <fdalloc>
    800057fc:	89aa                	mv	s3,a0
    800057fe:	0c054f63          	bltz	a0,800058dc <sys_open+0x166>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005802:	04449703          	lh	a4,68(s1)
    80005806:	478d                	li	a5,3
    80005808:	0ef70d63          	beq	a4,a5,80005902 <sys_open+0x18c>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000580c:	4789                	li	a5,2
    8000580e:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005812:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005816:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000581a:	f4c42783          	lw	a5,-180(s0)
    8000581e:	0017f713          	andi	a4,a5,1
    80005822:	00174713          	xori	a4,a4,1
    80005826:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    8000582a:	0037f713          	andi	a4,a5,3
    8000582e:	00e03733          	snez	a4,a4
    80005832:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005836:	4007f793          	andi	a5,a5,1024
    8000583a:	c791                	beqz	a5,80005846 <sys_open+0xd0>
    8000583c:	04449703          	lh	a4,68(s1)
    80005840:	4789                	li	a5,2
    80005842:	0cf70763          	beq	a4,a5,80005910 <sys_open+0x19a>
    itrunc(ip);
  }

  iunlock(ip);
    80005846:	8526                	mv	a0,s1
    80005848:	ffffe097          	auipc	ra,0xffffe
    8000584c:	f60080e7          	jalr	-160(ra) # 800037a8 <iunlock>
  end_op();
    80005850:	fffff097          	auipc	ra,0xfffff
    80005854:	8f6080e7          	jalr	-1802(ra) # 80004146 <end_op>

  return fd;
    80005858:	854e                	mv	a0,s3
    8000585a:	74aa                	ld	s1,168(sp)
    8000585c:	790a                	ld	s2,160(sp)
    8000585e:	69ea                	ld	s3,152(sp)
}
    80005860:	70ea                	ld	ra,184(sp)
    80005862:	744a                	ld	s0,176(sp)
    80005864:	6129                	addi	sp,sp,192
    80005866:	8082                	ret
      end_op();
    80005868:	fffff097          	auipc	ra,0xfffff
    8000586c:	8de080e7          	jalr	-1826(ra) # 80004146 <end_op>
      return -1;
    80005870:	557d                	li	a0,-1
    80005872:	74aa                	ld	s1,168(sp)
    80005874:	b7f5                	j	80005860 <sys_open+0xea>
    if((ip = namei(path)) == 0){
    80005876:	f5040513          	addi	a0,s0,-176
    8000587a:	ffffe097          	auipc	ra,0xffffe
    8000587e:	64c080e7          	jalr	1612(ra) # 80003ec6 <namei>
    80005882:	84aa                	mv	s1,a0
    80005884:	c90d                	beqz	a0,800058b6 <sys_open+0x140>
    ilock(ip);
    80005886:	ffffe097          	auipc	ra,0xffffe
    8000588a:	e5c080e7          	jalr	-420(ra) # 800036e2 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    8000588e:	04449703          	lh	a4,68(s1)
    80005892:	4785                	li	a5,1
    80005894:	f2f71ee3          	bne	a4,a5,800057d0 <sys_open+0x5a>
    80005898:	f4c42783          	lw	a5,-180(s0)
    8000589c:	d7a1                	beqz	a5,800057e4 <sys_open+0x6e>
      iunlockput(ip);
    8000589e:	8526                	mv	a0,s1
    800058a0:	ffffe097          	auipc	ra,0xffffe
    800058a4:	0a8080e7          	jalr	168(ra) # 80003948 <iunlockput>
      end_op();
    800058a8:	fffff097          	auipc	ra,0xfffff
    800058ac:	89e080e7          	jalr	-1890(ra) # 80004146 <end_op>
      return -1;
    800058b0:	557d                	li	a0,-1
    800058b2:	74aa                	ld	s1,168(sp)
    800058b4:	b775                	j	80005860 <sys_open+0xea>
      end_op();
    800058b6:	fffff097          	auipc	ra,0xfffff
    800058ba:	890080e7          	jalr	-1904(ra) # 80004146 <end_op>
      return -1;
    800058be:	557d                	li	a0,-1
    800058c0:	74aa                	ld	s1,168(sp)
    800058c2:	bf79                	j	80005860 <sys_open+0xea>
    iunlockput(ip);
    800058c4:	8526                	mv	a0,s1
    800058c6:	ffffe097          	auipc	ra,0xffffe
    800058ca:	082080e7          	jalr	130(ra) # 80003948 <iunlockput>
    end_op();
    800058ce:	fffff097          	auipc	ra,0xfffff
    800058d2:	878080e7          	jalr	-1928(ra) # 80004146 <end_op>
    return -1;
    800058d6:	557d                	li	a0,-1
    800058d8:	74aa                	ld	s1,168(sp)
    800058da:	b759                	j	80005860 <sys_open+0xea>
      fileclose(f);
    800058dc:	854a                	mv	a0,s2
    800058de:	fffff097          	auipc	ra,0xfffff
    800058e2:	cbe080e7          	jalr	-834(ra) # 8000459c <fileclose>
    800058e6:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800058e8:	8526                	mv	a0,s1
    800058ea:	ffffe097          	auipc	ra,0xffffe
    800058ee:	05e080e7          	jalr	94(ra) # 80003948 <iunlockput>
    end_op();
    800058f2:	fffff097          	auipc	ra,0xfffff
    800058f6:	854080e7          	jalr	-1964(ra) # 80004146 <end_op>
    return -1;
    800058fa:	557d                	li	a0,-1
    800058fc:	74aa                	ld	s1,168(sp)
    800058fe:	790a                	ld	s2,160(sp)
    80005900:	b785                	j	80005860 <sys_open+0xea>
    f->type = FD_DEVICE;
    80005902:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005906:	04649783          	lh	a5,70(s1)
    8000590a:	02f91223          	sh	a5,36(s2)
    8000590e:	b721                	j	80005816 <sys_open+0xa0>
    itrunc(ip);
    80005910:	8526                	mv	a0,s1
    80005912:	ffffe097          	auipc	ra,0xffffe
    80005916:	ee2080e7          	jalr	-286(ra) # 800037f4 <itrunc>
    8000591a:	b735                	j	80005846 <sys_open+0xd0>

000000008000591c <sys_mkdir>:

uint64
sys_mkdir(void)
{
    8000591c:	7175                	addi	sp,sp,-144
    8000591e:	e506                	sd	ra,136(sp)
    80005920:	e122                	sd	s0,128(sp)
    80005922:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005924:	ffffe097          	auipc	ra,0xffffe
    80005928:	7a8080e7          	jalr	1960(ra) # 800040cc <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000592c:	08000613          	li	a2,128
    80005930:	f7040593          	addi	a1,s0,-144
    80005934:	4501                	li	a0,0
    80005936:	ffffd097          	auipc	ra,0xffffd
    8000593a:	290080e7          	jalr	656(ra) # 80002bc6 <argstr>
    8000593e:	02054963          	bltz	a0,80005970 <sys_mkdir+0x54>
    80005942:	4681                	li	a3,0
    80005944:	4601                	li	a2,0
    80005946:	4585                	li	a1,1
    80005948:	f7040513          	addi	a0,s0,-144
    8000594c:	fffff097          	auipc	ra,0xfffff
    80005950:	7c4080e7          	jalr	1988(ra) # 80005110 <create>
    80005954:	cd11                	beqz	a0,80005970 <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005956:	ffffe097          	auipc	ra,0xffffe
    8000595a:	ff2080e7          	jalr	-14(ra) # 80003948 <iunlockput>
  end_op();
    8000595e:	ffffe097          	auipc	ra,0xffffe
    80005962:	7e8080e7          	jalr	2024(ra) # 80004146 <end_op>
  return 0;
    80005966:	4501                	li	a0,0
}
    80005968:	60aa                	ld	ra,136(sp)
    8000596a:	640a                	ld	s0,128(sp)
    8000596c:	6149                	addi	sp,sp,144
    8000596e:	8082                	ret
    end_op();
    80005970:	ffffe097          	auipc	ra,0xffffe
    80005974:	7d6080e7          	jalr	2006(ra) # 80004146 <end_op>
    return -1;
    80005978:	557d                	li	a0,-1
    8000597a:	b7fd                	j	80005968 <sys_mkdir+0x4c>

000000008000597c <sys_mknod>:

uint64
sys_mknod(void)
{
    8000597c:	7135                	addi	sp,sp,-160
    8000597e:	ed06                	sd	ra,152(sp)
    80005980:	e922                	sd	s0,144(sp)
    80005982:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005984:	ffffe097          	auipc	ra,0xffffe
    80005988:	748080e7          	jalr	1864(ra) # 800040cc <begin_op>
  argint(1, &major);
    8000598c:	f6c40593          	addi	a1,s0,-148
    80005990:	4505                	li	a0,1
    80005992:	ffffd097          	auipc	ra,0xffffd
    80005996:	1f4080e7          	jalr	500(ra) # 80002b86 <argint>
  argint(2, &minor);
    8000599a:	f6840593          	addi	a1,s0,-152
    8000599e:	4509                	li	a0,2
    800059a0:	ffffd097          	auipc	ra,0xffffd
    800059a4:	1e6080e7          	jalr	486(ra) # 80002b86 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800059a8:	08000613          	li	a2,128
    800059ac:	f7040593          	addi	a1,s0,-144
    800059b0:	4501                	li	a0,0
    800059b2:	ffffd097          	auipc	ra,0xffffd
    800059b6:	214080e7          	jalr	532(ra) # 80002bc6 <argstr>
    800059ba:	02054b63          	bltz	a0,800059f0 <sys_mknod+0x74>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800059be:	f6841683          	lh	a3,-152(s0)
    800059c2:	f6c41603          	lh	a2,-148(s0)
    800059c6:	458d                	li	a1,3
    800059c8:	f7040513          	addi	a0,s0,-144
    800059cc:	fffff097          	auipc	ra,0xfffff
    800059d0:	744080e7          	jalr	1860(ra) # 80005110 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800059d4:	cd11                	beqz	a0,800059f0 <sys_mknod+0x74>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800059d6:	ffffe097          	auipc	ra,0xffffe
    800059da:	f72080e7          	jalr	-142(ra) # 80003948 <iunlockput>
  end_op();
    800059de:	ffffe097          	auipc	ra,0xffffe
    800059e2:	768080e7          	jalr	1896(ra) # 80004146 <end_op>
  return 0;
    800059e6:	4501                	li	a0,0
}
    800059e8:	60ea                	ld	ra,152(sp)
    800059ea:	644a                	ld	s0,144(sp)
    800059ec:	610d                	addi	sp,sp,160
    800059ee:	8082                	ret
    end_op();
    800059f0:	ffffe097          	auipc	ra,0xffffe
    800059f4:	756080e7          	jalr	1878(ra) # 80004146 <end_op>
    return -1;
    800059f8:	557d                	li	a0,-1
    800059fa:	b7fd                	j	800059e8 <sys_mknod+0x6c>

00000000800059fc <sys_chdir>:

uint64
sys_chdir(void)
{
    800059fc:	7135                	addi	sp,sp,-160
    800059fe:	ed06                	sd	ra,152(sp)
    80005a00:	e922                	sd	s0,144(sp)
    80005a02:	e14a                	sd	s2,128(sp)
    80005a04:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005a06:	ffffc097          	auipc	ra,0xffffc
    80005a0a:	062080e7          	jalr	98(ra) # 80001a68 <myproc>
    80005a0e:	892a                	mv	s2,a0
  
  begin_op();
    80005a10:	ffffe097          	auipc	ra,0xffffe
    80005a14:	6bc080e7          	jalr	1724(ra) # 800040cc <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005a18:	08000613          	li	a2,128
    80005a1c:	f6040593          	addi	a1,s0,-160
    80005a20:	4501                	li	a0,0
    80005a22:	ffffd097          	auipc	ra,0xffffd
    80005a26:	1a4080e7          	jalr	420(ra) # 80002bc6 <argstr>
    80005a2a:	04054d63          	bltz	a0,80005a84 <sys_chdir+0x88>
    80005a2e:	e526                	sd	s1,136(sp)
    80005a30:	f6040513          	addi	a0,s0,-160
    80005a34:	ffffe097          	auipc	ra,0xffffe
    80005a38:	492080e7          	jalr	1170(ra) # 80003ec6 <namei>
    80005a3c:	84aa                	mv	s1,a0
    80005a3e:	c131                	beqz	a0,80005a82 <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80005a40:	ffffe097          	auipc	ra,0xffffe
    80005a44:	ca2080e7          	jalr	-862(ra) # 800036e2 <ilock>
  if(ip->type != T_DIR){
    80005a48:	04449703          	lh	a4,68(s1)
    80005a4c:	4785                	li	a5,1
    80005a4e:	04f71163          	bne	a4,a5,80005a90 <sys_chdir+0x94>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005a52:	8526                	mv	a0,s1
    80005a54:	ffffe097          	auipc	ra,0xffffe
    80005a58:	d54080e7          	jalr	-684(ra) # 800037a8 <iunlock>
  iput(p->cwd);
    80005a5c:	15093503          	ld	a0,336(s2)
    80005a60:	ffffe097          	auipc	ra,0xffffe
    80005a64:	e40080e7          	jalr	-448(ra) # 800038a0 <iput>
  end_op();
    80005a68:	ffffe097          	auipc	ra,0xffffe
    80005a6c:	6de080e7          	jalr	1758(ra) # 80004146 <end_op>
  p->cwd = ip;
    80005a70:	14993823          	sd	s1,336(s2)
  return 0;
    80005a74:	4501                	li	a0,0
    80005a76:	64aa                	ld	s1,136(sp)
}
    80005a78:	60ea                	ld	ra,152(sp)
    80005a7a:	644a                	ld	s0,144(sp)
    80005a7c:	690a                	ld	s2,128(sp)
    80005a7e:	610d                	addi	sp,sp,160
    80005a80:	8082                	ret
    80005a82:	64aa                	ld	s1,136(sp)
    end_op();
    80005a84:	ffffe097          	auipc	ra,0xffffe
    80005a88:	6c2080e7          	jalr	1730(ra) # 80004146 <end_op>
    return -1;
    80005a8c:	557d                	li	a0,-1
    80005a8e:	b7ed                	j	80005a78 <sys_chdir+0x7c>
    iunlockput(ip);
    80005a90:	8526                	mv	a0,s1
    80005a92:	ffffe097          	auipc	ra,0xffffe
    80005a96:	eb6080e7          	jalr	-330(ra) # 80003948 <iunlockput>
    end_op();
    80005a9a:	ffffe097          	auipc	ra,0xffffe
    80005a9e:	6ac080e7          	jalr	1708(ra) # 80004146 <end_op>
    return -1;
    80005aa2:	557d                	li	a0,-1
    80005aa4:	64aa                	ld	s1,136(sp)
    80005aa6:	bfc9                	j	80005a78 <sys_chdir+0x7c>

0000000080005aa8 <sys_exec>:

uint64
sys_exec(void)
{
    80005aa8:	7105                	addi	sp,sp,-480
    80005aaa:	ef86                	sd	ra,472(sp)
    80005aac:	eba2                	sd	s0,464(sp)
    80005aae:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005ab0:	e2840593          	addi	a1,s0,-472
    80005ab4:	4505                	li	a0,1
    80005ab6:	ffffd097          	auipc	ra,0xffffd
    80005aba:	0f0080e7          	jalr	240(ra) # 80002ba6 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80005abe:	08000613          	li	a2,128
    80005ac2:	f3040593          	addi	a1,s0,-208
    80005ac6:	4501                	li	a0,0
    80005ac8:	ffffd097          	auipc	ra,0xffffd
    80005acc:	0fe080e7          	jalr	254(ra) # 80002bc6 <argstr>
    80005ad0:	87aa                	mv	a5,a0
    return -1;
    80005ad2:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80005ad4:	0e07ce63          	bltz	a5,80005bd0 <sys_exec+0x128>
    80005ad8:	e7a6                	sd	s1,456(sp)
    80005ada:	e3ca                	sd	s2,448(sp)
    80005adc:	ff4e                	sd	s3,440(sp)
    80005ade:	fb52                	sd	s4,432(sp)
    80005ae0:	f756                	sd	s5,424(sp)
    80005ae2:	f35a                	sd	s6,416(sp)
    80005ae4:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005ae6:	e3040a13          	addi	s4,s0,-464
    80005aea:	10000613          	li	a2,256
    80005aee:	4581                	li	a1,0
    80005af0:	8552                	mv	a0,s4
    80005af2:	ffffb097          	auipc	ra,0xffffb
    80005af6:	244080e7          	jalr	580(ra) # 80000d36 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005afa:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005afc:	89d2                	mv	s3,s4
    80005afe:	4901                	li	s2,0
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005b00:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if(argv[i] == 0)
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005b04:	6b05                	lui	s6,0x1
    if(i >= NELEM(argv)){
    80005b06:	02000b93          	li	s7,32
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005b0a:	00391513          	slli	a0,s2,0x3
    80005b0e:	85d6                	mv	a1,s5
    80005b10:	e2843783          	ld	a5,-472(s0)
    80005b14:	953e                	add	a0,a0,a5
    80005b16:	ffffd097          	auipc	ra,0xffffd
    80005b1a:	fd2080e7          	jalr	-46(ra) # 80002ae8 <fetchaddr>
    80005b1e:	02054a63          	bltz	a0,80005b52 <sys_exec+0xaa>
    if(uarg == 0){
    80005b22:	e2043783          	ld	a5,-480(s0)
    80005b26:	cbb1                	beqz	a5,80005b7a <sys_exec+0xd2>
    argv[i] = kalloc();
    80005b28:	ffffb097          	auipc	ra,0xffffb
    80005b2c:	022080e7          	jalr	34(ra) # 80000b4a <kalloc>
    80005b30:	85aa                	mv	a1,a0
    80005b32:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005b36:	cd11                	beqz	a0,80005b52 <sys_exec+0xaa>
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005b38:	865a                	mv	a2,s6
    80005b3a:	e2043503          	ld	a0,-480(s0)
    80005b3e:	ffffd097          	auipc	ra,0xffffd
    80005b42:	ffc080e7          	jalr	-4(ra) # 80002b3a <fetchstr>
    80005b46:	00054663          	bltz	a0,80005b52 <sys_exec+0xaa>
    if(i >= NELEM(argv)){
    80005b4a:	0905                	addi	s2,s2,1
    80005b4c:	09a1                	addi	s3,s3,8
    80005b4e:	fb791ee3          	bne	s2,s7,80005b0a <sys_exec+0x62>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b52:	100a0a13          	addi	s4,s4,256
    80005b56:	6088                	ld	a0,0(s1)
    80005b58:	c525                	beqz	a0,80005bc0 <sys_exec+0x118>
    kfree(argv[i]);
    80005b5a:	ffffb097          	auipc	ra,0xffffb
    80005b5e:	ef2080e7          	jalr	-270(ra) # 80000a4c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b62:	04a1                	addi	s1,s1,8
    80005b64:	ff4499e3          	bne	s1,s4,80005b56 <sys_exec+0xae>
  return -1;
    80005b68:	557d                	li	a0,-1
    80005b6a:	64be                	ld	s1,456(sp)
    80005b6c:	691e                	ld	s2,448(sp)
    80005b6e:	79fa                	ld	s3,440(sp)
    80005b70:	7a5a                	ld	s4,432(sp)
    80005b72:	7aba                	ld	s5,424(sp)
    80005b74:	7b1a                	ld	s6,416(sp)
    80005b76:	6bfa                	ld	s7,408(sp)
    80005b78:	a8a1                	j	80005bd0 <sys_exec+0x128>
      argv[i] = 0;
    80005b7a:	0009079b          	sext.w	a5,s2
    80005b7e:	e3040593          	addi	a1,s0,-464
    80005b82:	078e                	slli	a5,a5,0x3
    80005b84:	97ae                	add	a5,a5,a1
    80005b86:	0007b023          	sd	zero,0(a5)
  int ret = exec(path, argv);
    80005b8a:	f3040513          	addi	a0,s0,-208
    80005b8e:	fffff097          	auipc	ra,0xfffff
    80005b92:	118080e7          	jalr	280(ra) # 80004ca6 <exec>
    80005b96:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b98:	100a0a13          	addi	s4,s4,256
    80005b9c:	6088                	ld	a0,0(s1)
    80005b9e:	c901                	beqz	a0,80005bae <sys_exec+0x106>
    kfree(argv[i]);
    80005ba0:	ffffb097          	auipc	ra,0xffffb
    80005ba4:	eac080e7          	jalr	-340(ra) # 80000a4c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005ba8:	04a1                	addi	s1,s1,8
    80005baa:	ff4499e3          	bne	s1,s4,80005b9c <sys_exec+0xf4>
  return ret;
    80005bae:	854a                	mv	a0,s2
    80005bb0:	64be                	ld	s1,456(sp)
    80005bb2:	691e                	ld	s2,448(sp)
    80005bb4:	79fa                	ld	s3,440(sp)
    80005bb6:	7a5a                	ld	s4,432(sp)
    80005bb8:	7aba                	ld	s5,424(sp)
    80005bba:	7b1a                	ld	s6,416(sp)
    80005bbc:	6bfa                	ld	s7,408(sp)
    80005bbe:	a809                	j	80005bd0 <sys_exec+0x128>
  return -1;
    80005bc0:	557d                	li	a0,-1
    80005bc2:	64be                	ld	s1,456(sp)
    80005bc4:	691e                	ld	s2,448(sp)
    80005bc6:	79fa                	ld	s3,440(sp)
    80005bc8:	7a5a                	ld	s4,432(sp)
    80005bca:	7aba                	ld	s5,424(sp)
    80005bcc:	7b1a                	ld	s6,416(sp)
    80005bce:	6bfa                	ld	s7,408(sp)
}
    80005bd0:	60fe                	ld	ra,472(sp)
    80005bd2:	645e                	ld	s0,464(sp)
    80005bd4:	613d                	addi	sp,sp,480
    80005bd6:	8082                	ret

0000000080005bd8 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005bd8:	7139                	addi	sp,sp,-64
    80005bda:	fc06                	sd	ra,56(sp)
    80005bdc:	f822                	sd	s0,48(sp)
    80005bde:	f426                	sd	s1,40(sp)
    80005be0:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005be2:	ffffc097          	auipc	ra,0xffffc
    80005be6:	e86080e7          	jalr	-378(ra) # 80001a68 <myproc>
    80005bea:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005bec:	fd840593          	addi	a1,s0,-40
    80005bf0:	4501                	li	a0,0
    80005bf2:	ffffd097          	auipc	ra,0xffffd
    80005bf6:	fb4080e7          	jalr	-76(ra) # 80002ba6 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80005bfa:	fc840593          	addi	a1,s0,-56
    80005bfe:	fd040513          	addi	a0,s0,-48
    80005c02:	fffff097          	auipc	ra,0xfffff
    80005c06:	d0e080e7          	jalr	-754(ra) # 80004910 <pipealloc>
    return -1;
    80005c0a:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005c0c:	0c054463          	bltz	a0,80005cd4 <sys_pipe+0xfc>
  fd0 = -1;
    80005c10:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005c14:	fd043503          	ld	a0,-48(s0)
    80005c18:	fffff097          	auipc	ra,0xfffff
    80005c1c:	4b6080e7          	jalr	1206(ra) # 800050ce <fdalloc>
    80005c20:	fca42223          	sw	a0,-60(s0)
    80005c24:	08054b63          	bltz	a0,80005cba <sys_pipe+0xe2>
    80005c28:	fc843503          	ld	a0,-56(s0)
    80005c2c:	fffff097          	auipc	ra,0xfffff
    80005c30:	4a2080e7          	jalr	1186(ra) # 800050ce <fdalloc>
    80005c34:	fca42023          	sw	a0,-64(s0)
    80005c38:	06054863          	bltz	a0,80005ca8 <sys_pipe+0xd0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005c3c:	4691                	li	a3,4
    80005c3e:	fc440613          	addi	a2,s0,-60
    80005c42:	fd843583          	ld	a1,-40(s0)
    80005c46:	68a8                	ld	a0,80(s1)
    80005c48:	ffffc097          	auipc	ra,0xffffc
    80005c4c:	ac8080e7          	jalr	-1336(ra) # 80001710 <copyout>
    80005c50:	02054063          	bltz	a0,80005c70 <sys_pipe+0x98>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005c54:	4691                	li	a3,4
    80005c56:	fc040613          	addi	a2,s0,-64
    80005c5a:	fd843583          	ld	a1,-40(s0)
    80005c5e:	95b6                	add	a1,a1,a3
    80005c60:	68a8                	ld	a0,80(s1)
    80005c62:	ffffc097          	auipc	ra,0xffffc
    80005c66:	aae080e7          	jalr	-1362(ra) # 80001710 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005c6a:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005c6c:	06055463          	bgez	a0,80005cd4 <sys_pipe+0xfc>
    p->ofile[fd0] = 0;
    80005c70:	fc442783          	lw	a5,-60(s0)
    80005c74:	07e9                	addi	a5,a5,26
    80005c76:	078e                	slli	a5,a5,0x3
    80005c78:	97a6                	add	a5,a5,s1
    80005c7a:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005c7e:	fc042783          	lw	a5,-64(s0)
    80005c82:	07e9                	addi	a5,a5,26
    80005c84:	078e                	slli	a5,a5,0x3
    80005c86:	94be                	add	s1,s1,a5
    80005c88:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005c8c:	fd043503          	ld	a0,-48(s0)
    80005c90:	fffff097          	auipc	ra,0xfffff
    80005c94:	90c080e7          	jalr	-1780(ra) # 8000459c <fileclose>
    fileclose(wf);
    80005c98:	fc843503          	ld	a0,-56(s0)
    80005c9c:	fffff097          	auipc	ra,0xfffff
    80005ca0:	900080e7          	jalr	-1792(ra) # 8000459c <fileclose>
    return -1;
    80005ca4:	57fd                	li	a5,-1
    80005ca6:	a03d                	j	80005cd4 <sys_pipe+0xfc>
    if(fd0 >= 0)
    80005ca8:	fc442783          	lw	a5,-60(s0)
    80005cac:	0007c763          	bltz	a5,80005cba <sys_pipe+0xe2>
      p->ofile[fd0] = 0;
    80005cb0:	07e9                	addi	a5,a5,26
    80005cb2:	078e                	slli	a5,a5,0x3
    80005cb4:	97a6                	add	a5,a5,s1
    80005cb6:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005cba:	fd043503          	ld	a0,-48(s0)
    80005cbe:	fffff097          	auipc	ra,0xfffff
    80005cc2:	8de080e7          	jalr	-1826(ra) # 8000459c <fileclose>
    fileclose(wf);
    80005cc6:	fc843503          	ld	a0,-56(s0)
    80005cca:	fffff097          	auipc	ra,0xfffff
    80005cce:	8d2080e7          	jalr	-1838(ra) # 8000459c <fileclose>
    return -1;
    80005cd2:	57fd                	li	a5,-1
}
    80005cd4:	853e                	mv	a0,a5
    80005cd6:	70e2                	ld	ra,56(sp)
    80005cd8:	7442                	ld	s0,48(sp)
    80005cda:	74a2                	ld	s1,40(sp)
    80005cdc:	6121                	addi	sp,sp,64
    80005cde:	8082                	ret

0000000080005ce0 <kernelvec>:
    80005ce0:	7111                	addi	sp,sp,-256
    80005ce2:	e006                	sd	ra,0(sp)
    80005ce4:	e40a                	sd	sp,8(sp)
    80005ce6:	e80e                	sd	gp,16(sp)
    80005ce8:	ec12                	sd	tp,24(sp)
    80005cea:	f016                	sd	t0,32(sp)
    80005cec:	f41a                	sd	t1,40(sp)
    80005cee:	f81e                	sd	t2,48(sp)
    80005cf0:	fc22                	sd	s0,56(sp)
    80005cf2:	e0a6                	sd	s1,64(sp)
    80005cf4:	e4aa                	sd	a0,72(sp)
    80005cf6:	e8ae                	sd	a1,80(sp)
    80005cf8:	ecb2                	sd	a2,88(sp)
    80005cfa:	f0b6                	sd	a3,96(sp)
    80005cfc:	f4ba                	sd	a4,104(sp)
    80005cfe:	f8be                	sd	a5,112(sp)
    80005d00:	fcc2                	sd	a6,120(sp)
    80005d02:	e146                	sd	a7,128(sp)
    80005d04:	e54a                	sd	s2,136(sp)
    80005d06:	e94e                	sd	s3,144(sp)
    80005d08:	ed52                	sd	s4,152(sp)
    80005d0a:	f156                	sd	s5,160(sp)
    80005d0c:	f55a                	sd	s6,168(sp)
    80005d0e:	f95e                	sd	s7,176(sp)
    80005d10:	fd62                	sd	s8,184(sp)
    80005d12:	e1e6                	sd	s9,192(sp)
    80005d14:	e5ea                	sd	s10,200(sp)
    80005d16:	e9ee                	sd	s11,208(sp)
    80005d18:	edf2                	sd	t3,216(sp)
    80005d1a:	f1f6                	sd	t4,224(sp)
    80005d1c:	f5fa                	sd	t5,232(sp)
    80005d1e:	f9fe                	sd	t6,240(sp)
    80005d20:	c95fc0ef          	jal	800029b4 <kerneltrap>
    80005d24:	6082                	ld	ra,0(sp)
    80005d26:	6122                	ld	sp,8(sp)
    80005d28:	61c2                	ld	gp,16(sp)
    80005d2a:	7282                	ld	t0,32(sp)
    80005d2c:	7322                	ld	t1,40(sp)
    80005d2e:	73c2                	ld	t2,48(sp)
    80005d30:	7462                	ld	s0,56(sp)
    80005d32:	6486                	ld	s1,64(sp)
    80005d34:	6526                	ld	a0,72(sp)
    80005d36:	65c6                	ld	a1,80(sp)
    80005d38:	6666                	ld	a2,88(sp)
    80005d3a:	7686                	ld	a3,96(sp)
    80005d3c:	7726                	ld	a4,104(sp)
    80005d3e:	77c6                	ld	a5,112(sp)
    80005d40:	7866                	ld	a6,120(sp)
    80005d42:	688a                	ld	a7,128(sp)
    80005d44:	692a                	ld	s2,136(sp)
    80005d46:	69ca                	ld	s3,144(sp)
    80005d48:	6a6a                	ld	s4,152(sp)
    80005d4a:	7a8a                	ld	s5,160(sp)
    80005d4c:	7b2a                	ld	s6,168(sp)
    80005d4e:	7bca                	ld	s7,176(sp)
    80005d50:	7c6a                	ld	s8,184(sp)
    80005d52:	6c8e                	ld	s9,192(sp)
    80005d54:	6d2e                	ld	s10,200(sp)
    80005d56:	6dce                	ld	s11,208(sp)
    80005d58:	6e6e                	ld	t3,216(sp)
    80005d5a:	7e8e                	ld	t4,224(sp)
    80005d5c:	7f2e                	ld	t5,232(sp)
    80005d5e:	7fce                	ld	t6,240(sp)
    80005d60:	6111                	addi	sp,sp,256
    80005d62:	10200073          	sret
    80005d66:	00000013          	nop
    80005d6a:	00000013          	nop
    80005d6e:	0001                	nop

0000000080005d70 <timervec>:
    80005d70:	34051573          	csrrw	a0,mscratch,a0
    80005d74:	e10c                	sd	a1,0(a0)
    80005d76:	e510                	sd	a2,8(a0)
    80005d78:	e914                	sd	a3,16(a0)
    80005d7a:	6d0c                	ld	a1,24(a0)
    80005d7c:	7110                	ld	a2,32(a0)
    80005d7e:	6194                	ld	a3,0(a1)
    80005d80:	96b2                	add	a3,a3,a2
    80005d82:	e194                	sd	a3,0(a1)
    80005d84:	4589                	li	a1,2
    80005d86:	14459073          	csrw	sip,a1
    80005d8a:	6914                	ld	a3,16(a0)
    80005d8c:	6510                	ld	a2,8(a0)
    80005d8e:	610c                	ld	a1,0(a0)
    80005d90:	34051573          	csrrw	a0,mscratch,a0
    80005d94:	30200073          	mret
    80005d98:	0001                	nop

0000000080005d9a <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005d9a:	1141                	addi	sp,sp,-16
    80005d9c:	e406                	sd	ra,8(sp)
    80005d9e:	e022                	sd	s0,0(sp)
    80005da0:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005da2:	0c000737          	lui	a4,0xc000
    80005da6:	4785                	li	a5,1
    80005da8:	d71c                	sw	a5,40(a4)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80005daa:	c35c                	sw	a5,4(a4)
}
    80005dac:	60a2                	ld	ra,8(sp)
    80005dae:	6402                	ld	s0,0(sp)
    80005db0:	0141                	addi	sp,sp,16
    80005db2:	8082                	ret

0000000080005db4 <plicinithart>:

void
plicinithart(void)
{
    80005db4:	1141                	addi	sp,sp,-16
    80005db6:	e406                	sd	ra,8(sp)
    80005db8:	e022                	sd	s0,0(sp)
    80005dba:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005dbc:	ffffc097          	auipc	ra,0xffffc
    80005dc0:	c78080e7          	jalr	-904(ra) # 80001a34 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005dc4:	0085171b          	slliw	a4,a0,0x8
    80005dc8:	0c0027b7          	lui	a5,0xc002
    80005dcc:	97ba                	add	a5,a5,a4
    80005dce:	40200713          	li	a4,1026
    80005dd2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005dd6:	00d5151b          	slliw	a0,a0,0xd
    80005dda:	0c2017b7          	lui	a5,0xc201
    80005dde:	97aa                	add	a5,a5,a0
    80005de0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005de4:	60a2                	ld	ra,8(sp)
    80005de6:	6402                	ld	s0,0(sp)
    80005de8:	0141                	addi	sp,sp,16
    80005dea:	8082                	ret

0000000080005dec <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005dec:	1141                	addi	sp,sp,-16
    80005dee:	e406                	sd	ra,8(sp)
    80005df0:	e022                	sd	s0,0(sp)
    80005df2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005df4:	ffffc097          	auipc	ra,0xffffc
    80005df8:	c40080e7          	jalr	-960(ra) # 80001a34 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005dfc:	00d5151b          	slliw	a0,a0,0xd
    80005e00:	0c2017b7          	lui	a5,0xc201
    80005e04:	97aa                	add	a5,a5,a0
  return irq;
}
    80005e06:	43c8                	lw	a0,4(a5)
    80005e08:	60a2                	ld	ra,8(sp)
    80005e0a:	6402                	ld	s0,0(sp)
    80005e0c:	0141                	addi	sp,sp,16
    80005e0e:	8082                	ret

0000000080005e10 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005e10:	1101                	addi	sp,sp,-32
    80005e12:	ec06                	sd	ra,24(sp)
    80005e14:	e822                	sd	s0,16(sp)
    80005e16:	e426                	sd	s1,8(sp)
    80005e18:	1000                	addi	s0,sp,32
    80005e1a:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005e1c:	ffffc097          	auipc	ra,0xffffc
    80005e20:	c18080e7          	jalr	-1000(ra) # 80001a34 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80005e24:	00d5179b          	slliw	a5,a0,0xd
    80005e28:	0c201737          	lui	a4,0xc201
    80005e2c:	97ba                	add	a5,a5,a4
    80005e2e:	c3c4                	sw	s1,4(a5)
}
    80005e30:	60e2                	ld	ra,24(sp)
    80005e32:	6442                	ld	s0,16(sp)
    80005e34:	64a2                	ld	s1,8(sp)
    80005e36:	6105                	addi	sp,sp,32
    80005e38:	8082                	ret

0000000080005e3a <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005e3a:	1141                	addi	sp,sp,-16
    80005e3c:	e406                	sd	ra,8(sp)
    80005e3e:	e022                	sd	s0,0(sp)
    80005e40:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80005e42:	479d                	li	a5,7
    80005e44:	04a7cc63          	blt	a5,a0,80005e9c <free_desc+0x62>
    panic("free_desc 1");
  if(disk.free[i])
    80005e48:	0001c797          	auipc	a5,0x1c
    80005e4c:	db878793          	addi	a5,a5,-584 # 80021c00 <disk>
    80005e50:	97aa                	add	a5,a5,a0
    80005e52:	0187c783          	lbu	a5,24(a5)
    80005e56:	ebb9                	bnez	a5,80005eac <free_desc+0x72>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005e58:	00451693          	slli	a3,a0,0x4
    80005e5c:	0001c797          	auipc	a5,0x1c
    80005e60:	da478793          	addi	a5,a5,-604 # 80021c00 <disk>
    80005e64:	6398                	ld	a4,0(a5)
    80005e66:	9736                	add	a4,a4,a3
    80005e68:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80005e6c:	6398                	ld	a4,0(a5)
    80005e6e:	9736                	add	a4,a4,a3
    80005e70:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005e74:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005e78:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005e7c:	97aa                	add	a5,a5,a0
    80005e7e:	4705                	li	a4,1
    80005e80:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005e84:	0001c517          	auipc	a0,0x1c
    80005e88:	d9450513          	addi	a0,a0,-620 # 80021c18 <disk+0x18>
    80005e8c:	ffffc097          	auipc	ra,0xffffc
    80005e90:	2ea080e7          	jalr	746(ra) # 80002176 <wakeup>
}
    80005e94:	60a2                	ld	ra,8(sp)
    80005e96:	6402                	ld	s0,0(sp)
    80005e98:	0141                	addi	sp,sp,16
    80005e9a:	8082                	ret
    panic("free_desc 1");
    80005e9c:	00002517          	auipc	a0,0x2
    80005ea0:	78c50513          	addi	a0,a0,1932 # 80008628 <etext+0x628>
    80005ea4:	ffffa097          	auipc	ra,0xffffa
    80005ea8:	6bc080e7          	jalr	1724(ra) # 80000560 <panic>
    panic("free_desc 2");
    80005eac:	00002517          	auipc	a0,0x2
    80005eb0:	78c50513          	addi	a0,a0,1932 # 80008638 <etext+0x638>
    80005eb4:	ffffa097          	auipc	ra,0xffffa
    80005eb8:	6ac080e7          	jalr	1708(ra) # 80000560 <panic>

0000000080005ebc <virtio_disk_init>:
{
    80005ebc:	1101                	addi	sp,sp,-32
    80005ebe:	ec06                	sd	ra,24(sp)
    80005ec0:	e822                	sd	s0,16(sp)
    80005ec2:	e426                	sd	s1,8(sp)
    80005ec4:	e04a                	sd	s2,0(sp)
    80005ec6:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005ec8:	00002597          	auipc	a1,0x2
    80005ecc:	78058593          	addi	a1,a1,1920 # 80008648 <etext+0x648>
    80005ed0:	0001c517          	auipc	a0,0x1c
    80005ed4:	e5850513          	addi	a0,a0,-424 # 80021d28 <disk+0x128>
    80005ed8:	ffffb097          	auipc	ra,0xffffb
    80005edc:	cd2080e7          	jalr	-814(ra) # 80000baa <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005ee0:	100017b7          	lui	a5,0x10001
    80005ee4:	4398                	lw	a4,0(a5)
    80005ee6:	2701                	sext.w	a4,a4
    80005ee8:	747277b7          	lui	a5,0x74727
    80005eec:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005ef0:	16f71463          	bne	a4,a5,80006058 <virtio_disk_init+0x19c>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005ef4:	100017b7          	lui	a5,0x10001
    80005ef8:	43dc                	lw	a5,4(a5)
    80005efa:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005efc:	4709                	li	a4,2
    80005efe:	14e79d63          	bne	a5,a4,80006058 <virtio_disk_init+0x19c>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f02:	100017b7          	lui	a5,0x10001
    80005f06:	479c                	lw	a5,8(a5)
    80005f08:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005f0a:	14e79763          	bne	a5,a4,80006058 <virtio_disk_init+0x19c>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005f0e:	100017b7          	lui	a5,0x10001
    80005f12:	47d8                	lw	a4,12(a5)
    80005f14:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f16:	554d47b7          	lui	a5,0x554d4
    80005f1a:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005f1e:	12f71d63          	bne	a4,a5,80006058 <virtio_disk_init+0x19c>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f22:	100017b7          	lui	a5,0x10001
    80005f26:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f2a:	4705                	li	a4,1
    80005f2c:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f2e:	470d                	li	a4,3
    80005f30:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005f32:	10001737          	lui	a4,0x10001
    80005f36:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005f38:	c7ffe6b7          	lui	a3,0xc7ffe
    80005f3c:	75f68693          	addi	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47fdca1f>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005f40:	8f75                	and	a4,a4,a3
    80005f42:	100016b7          	lui	a3,0x10001
    80005f46:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f48:	472d                	li	a4,11
    80005f4a:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f4c:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005f50:	439c                	lw	a5,0(a5)
    80005f52:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005f56:	8ba1                	andi	a5,a5,8
    80005f58:	10078863          	beqz	a5,80006068 <virtio_disk_init+0x1ac>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005f5c:	100017b7          	lui	a5,0x10001
    80005f60:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80005f64:	43fc                	lw	a5,68(a5)
    80005f66:	2781                	sext.w	a5,a5
    80005f68:	10079863          	bnez	a5,80006078 <virtio_disk_init+0x1bc>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005f6c:	100017b7          	lui	a5,0x10001
    80005f70:	5bdc                	lw	a5,52(a5)
    80005f72:	2781                	sext.w	a5,a5
  if(max == 0)
    80005f74:	10078a63          	beqz	a5,80006088 <virtio_disk_init+0x1cc>
  if(max < NUM)
    80005f78:	471d                	li	a4,7
    80005f7a:	10f77f63          	bgeu	a4,a5,80006098 <virtio_disk_init+0x1dc>
  disk.desc = kalloc();
    80005f7e:	ffffb097          	auipc	ra,0xffffb
    80005f82:	bcc080e7          	jalr	-1076(ra) # 80000b4a <kalloc>
    80005f86:	0001c497          	auipc	s1,0x1c
    80005f8a:	c7a48493          	addi	s1,s1,-902 # 80021c00 <disk>
    80005f8e:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005f90:	ffffb097          	auipc	ra,0xffffb
    80005f94:	bba080e7          	jalr	-1094(ra) # 80000b4a <kalloc>
    80005f98:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005f9a:	ffffb097          	auipc	ra,0xffffb
    80005f9e:	bb0080e7          	jalr	-1104(ra) # 80000b4a <kalloc>
    80005fa2:	87aa                	mv	a5,a0
    80005fa4:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80005fa6:	6088                	ld	a0,0(s1)
    80005fa8:	10050063          	beqz	a0,800060a8 <virtio_disk_init+0x1ec>
    80005fac:	0001c717          	auipc	a4,0x1c
    80005fb0:	c5c73703          	ld	a4,-932(a4) # 80021c08 <disk+0x8>
    80005fb4:	cb75                	beqz	a4,800060a8 <virtio_disk_init+0x1ec>
    80005fb6:	cbed                	beqz	a5,800060a8 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    80005fb8:	6605                	lui	a2,0x1
    80005fba:	4581                	li	a1,0
    80005fbc:	ffffb097          	auipc	ra,0xffffb
    80005fc0:	d7a080e7          	jalr	-646(ra) # 80000d36 <memset>
  memset(disk.avail, 0, PGSIZE);
    80005fc4:	0001c497          	auipc	s1,0x1c
    80005fc8:	c3c48493          	addi	s1,s1,-964 # 80021c00 <disk>
    80005fcc:	6605                	lui	a2,0x1
    80005fce:	4581                	li	a1,0
    80005fd0:	6488                	ld	a0,8(s1)
    80005fd2:	ffffb097          	auipc	ra,0xffffb
    80005fd6:	d64080e7          	jalr	-668(ra) # 80000d36 <memset>
  memset(disk.used, 0, PGSIZE);
    80005fda:	6605                	lui	a2,0x1
    80005fdc:	4581                	li	a1,0
    80005fde:	6888                	ld	a0,16(s1)
    80005fe0:	ffffb097          	auipc	ra,0xffffb
    80005fe4:	d56080e7          	jalr	-682(ra) # 80000d36 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005fe8:	100017b7          	lui	a5,0x10001
    80005fec:	4721                	li	a4,8
    80005fee:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005ff0:	4098                	lw	a4,0(s1)
    80005ff2:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005ff6:	40d8                	lw	a4,4(s1)
    80005ff8:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005ffc:	649c                	ld	a5,8(s1)
    80005ffe:	0007869b          	sext.w	a3,a5
    80006002:	10001737          	lui	a4,0x10001
    80006006:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    8000600a:	9781                	srai	a5,a5,0x20
    8000600c:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80006010:	689c                	ld	a5,16(s1)
    80006012:	0007869b          	sext.w	a3,a5
    80006016:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000601a:	9781                	srai	a5,a5,0x20
    8000601c:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006020:	4785                	li	a5,1
    80006022:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80006024:	00f48c23          	sb	a5,24(s1)
    80006028:	00f48ca3          	sb	a5,25(s1)
    8000602c:	00f48d23          	sb	a5,26(s1)
    80006030:	00f48da3          	sb	a5,27(s1)
    80006034:	00f48e23          	sb	a5,28(s1)
    80006038:	00f48ea3          	sb	a5,29(s1)
    8000603c:	00f48f23          	sb	a5,30(s1)
    80006040:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80006044:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80006048:	07272823          	sw	s2,112(a4)
}
    8000604c:	60e2                	ld	ra,24(sp)
    8000604e:	6442                	ld	s0,16(sp)
    80006050:	64a2                	ld	s1,8(sp)
    80006052:	6902                	ld	s2,0(sp)
    80006054:	6105                	addi	sp,sp,32
    80006056:	8082                	ret
    panic("could not find virtio disk");
    80006058:	00002517          	auipc	a0,0x2
    8000605c:	60050513          	addi	a0,a0,1536 # 80008658 <etext+0x658>
    80006060:	ffffa097          	auipc	ra,0xffffa
    80006064:	500080e7          	jalr	1280(ra) # 80000560 <panic>
    panic("virtio disk FEATURES_OK unset");
    80006068:	00002517          	auipc	a0,0x2
    8000606c:	61050513          	addi	a0,a0,1552 # 80008678 <etext+0x678>
    80006070:	ffffa097          	auipc	ra,0xffffa
    80006074:	4f0080e7          	jalr	1264(ra) # 80000560 <panic>
    panic("virtio disk should not be ready");
    80006078:	00002517          	auipc	a0,0x2
    8000607c:	62050513          	addi	a0,a0,1568 # 80008698 <etext+0x698>
    80006080:	ffffa097          	auipc	ra,0xffffa
    80006084:	4e0080e7          	jalr	1248(ra) # 80000560 <panic>
    panic("virtio disk has no queue 0");
    80006088:	00002517          	auipc	a0,0x2
    8000608c:	63050513          	addi	a0,a0,1584 # 800086b8 <etext+0x6b8>
    80006090:	ffffa097          	auipc	ra,0xffffa
    80006094:	4d0080e7          	jalr	1232(ra) # 80000560 <panic>
    panic("virtio disk max queue too short");
    80006098:	00002517          	auipc	a0,0x2
    8000609c:	64050513          	addi	a0,a0,1600 # 800086d8 <etext+0x6d8>
    800060a0:	ffffa097          	auipc	ra,0xffffa
    800060a4:	4c0080e7          	jalr	1216(ra) # 80000560 <panic>
    panic("virtio disk kalloc");
    800060a8:	00002517          	auipc	a0,0x2
    800060ac:	65050513          	addi	a0,a0,1616 # 800086f8 <etext+0x6f8>
    800060b0:	ffffa097          	auipc	ra,0xffffa
    800060b4:	4b0080e7          	jalr	1200(ra) # 80000560 <panic>

00000000800060b8 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800060b8:	711d                	addi	sp,sp,-96
    800060ba:	ec86                	sd	ra,88(sp)
    800060bc:	e8a2                	sd	s0,80(sp)
    800060be:	e4a6                	sd	s1,72(sp)
    800060c0:	e0ca                	sd	s2,64(sp)
    800060c2:	fc4e                	sd	s3,56(sp)
    800060c4:	f852                	sd	s4,48(sp)
    800060c6:	f456                	sd	s5,40(sp)
    800060c8:	f05a                	sd	s6,32(sp)
    800060ca:	ec5e                	sd	s7,24(sp)
    800060cc:	e862                	sd	s8,16(sp)
    800060ce:	1080                	addi	s0,sp,96
    800060d0:	89aa                	mv	s3,a0
    800060d2:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800060d4:	00c52b83          	lw	s7,12(a0)
    800060d8:	001b9b9b          	slliw	s7,s7,0x1
    800060dc:	1b82                	slli	s7,s7,0x20
    800060de:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    800060e2:	0001c517          	auipc	a0,0x1c
    800060e6:	c4650513          	addi	a0,a0,-954 # 80021d28 <disk+0x128>
    800060ea:	ffffb097          	auipc	ra,0xffffb
    800060ee:	b54080e7          	jalr	-1196(ra) # 80000c3e <acquire>
  for(int i = 0; i < NUM; i++){
    800060f2:	44a1                	li	s1,8
      disk.free[i] = 0;
    800060f4:	0001ca97          	auipc	s5,0x1c
    800060f8:	b0ca8a93          	addi	s5,s5,-1268 # 80021c00 <disk>
  for(int i = 0; i < 3; i++){
    800060fc:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    800060fe:	5c7d                	li	s8,-1
    80006100:	a885                	j	80006170 <virtio_disk_rw+0xb8>
      disk.free[i] = 0;
    80006102:	00fa8733          	add	a4,s5,a5
    80006106:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    8000610a:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    8000610c:	0207c563          	bltz	a5,80006136 <virtio_disk_rw+0x7e>
  for(int i = 0; i < 3; i++){
    80006110:	2905                	addiw	s2,s2,1
    80006112:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80006114:	07490263          	beq	s2,s4,80006178 <virtio_disk_rw+0xc0>
    idx[i] = alloc_desc();
    80006118:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    8000611a:	0001c717          	auipc	a4,0x1c
    8000611e:	ae670713          	addi	a4,a4,-1306 # 80021c00 <disk>
    80006122:	4781                	li	a5,0
    if(disk.free[i]){
    80006124:	01874683          	lbu	a3,24(a4)
    80006128:	fee9                	bnez	a3,80006102 <virtio_disk_rw+0x4a>
  for(int i = 0; i < NUM; i++){
    8000612a:	2785                	addiw	a5,a5,1
    8000612c:	0705                	addi	a4,a4,1
    8000612e:	fe979be3          	bne	a5,s1,80006124 <virtio_disk_rw+0x6c>
    idx[i] = alloc_desc();
    80006132:	0185a023          	sw	s8,0(a1)
      for(int j = 0; j < i; j++)
    80006136:	03205163          	blez	s2,80006158 <virtio_disk_rw+0xa0>
        free_desc(idx[j]);
    8000613a:	fa042503          	lw	a0,-96(s0)
    8000613e:	00000097          	auipc	ra,0x0
    80006142:	cfc080e7          	jalr	-772(ra) # 80005e3a <free_desc>
      for(int j = 0; j < i; j++)
    80006146:	4785                	li	a5,1
    80006148:	0127d863          	bge	a5,s2,80006158 <virtio_disk_rw+0xa0>
        free_desc(idx[j]);
    8000614c:	fa442503          	lw	a0,-92(s0)
    80006150:	00000097          	auipc	ra,0x0
    80006154:	cea080e7          	jalr	-790(ra) # 80005e3a <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006158:	0001c597          	auipc	a1,0x1c
    8000615c:	bd058593          	addi	a1,a1,-1072 # 80021d28 <disk+0x128>
    80006160:	0001c517          	auipc	a0,0x1c
    80006164:	ab850513          	addi	a0,a0,-1352 # 80021c18 <disk+0x18>
    80006168:	ffffc097          	auipc	ra,0xffffc
    8000616c:	faa080e7          	jalr	-86(ra) # 80002112 <sleep>
  for(int i = 0; i < 3; i++){
    80006170:	fa040613          	addi	a2,s0,-96
    80006174:	4901                	li	s2,0
    80006176:	b74d                	j	80006118 <virtio_disk_rw+0x60>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006178:	fa042503          	lw	a0,-96(s0)
    8000617c:	00451693          	slli	a3,a0,0x4

  if(write)
    80006180:	0001c797          	auipc	a5,0x1c
    80006184:	a8078793          	addi	a5,a5,-1408 # 80021c00 <disk>
    80006188:	00a50713          	addi	a4,a0,10
    8000618c:	0712                	slli	a4,a4,0x4
    8000618e:	973e                	add	a4,a4,a5
    80006190:	01603633          	snez	a2,s6
    80006194:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80006196:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000619a:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    8000619e:	6398                	ld	a4,0(a5)
    800061a0:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800061a2:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    800061a6:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    800061a8:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800061aa:	6390                	ld	a2,0(a5)
    800061ac:	00d605b3          	add	a1,a2,a3
    800061b0:	4741                	li	a4,16
    800061b2:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800061b4:	4805                	li	a6,1
    800061b6:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    800061ba:	fa442703          	lw	a4,-92(s0)
    800061be:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    800061c2:	0712                	slli	a4,a4,0x4
    800061c4:	963a                	add	a2,a2,a4
    800061c6:	05898593          	addi	a1,s3,88
    800061ca:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800061cc:	0007b883          	ld	a7,0(a5)
    800061d0:	9746                	add	a4,a4,a7
    800061d2:	40000613          	li	a2,1024
    800061d6:	c710                	sw	a2,8(a4)
  if(write)
    800061d8:	001b3613          	seqz	a2,s6
    800061dc:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800061e0:	01066633          	or	a2,a2,a6
    800061e4:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800061e8:	fa842583          	lw	a1,-88(s0)
    800061ec:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800061f0:	00250613          	addi	a2,a0,2
    800061f4:	0612                	slli	a2,a2,0x4
    800061f6:	963e                	add	a2,a2,a5
    800061f8:	577d                	li	a4,-1
    800061fa:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    800061fe:	0592                	slli	a1,a1,0x4
    80006200:	98ae                	add	a7,a7,a1
    80006202:	03068713          	addi	a4,a3,48
    80006206:	973e                	add	a4,a4,a5
    80006208:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    8000620c:	6398                	ld	a4,0(a5)
    8000620e:	972e                	add	a4,a4,a1
    80006210:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006214:	4689                	li	a3,2
    80006216:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    8000621a:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    8000621e:	0109a223          	sw	a6,4(s3)
  disk.info[idx[0]].b = b;
    80006222:	01363423          	sd	s3,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80006226:	6794                	ld	a3,8(a5)
    80006228:	0026d703          	lhu	a4,2(a3)
    8000622c:	8b1d                	andi	a4,a4,7
    8000622e:	0706                	slli	a4,a4,0x1
    80006230:	96ba                	add	a3,a3,a4
    80006232:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80006236:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    8000623a:	6798                	ld	a4,8(a5)
    8000623c:	00275783          	lhu	a5,2(a4)
    80006240:	2785                	addiw	a5,a5,1
    80006242:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80006246:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    8000624a:	100017b7          	lui	a5,0x10001
    8000624e:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80006252:	0049a783          	lw	a5,4(s3)
    sleep(b, &disk.vdisk_lock);
    80006256:	0001c917          	auipc	s2,0x1c
    8000625a:	ad290913          	addi	s2,s2,-1326 # 80021d28 <disk+0x128>
  while(b->disk == 1) {
    8000625e:	84c2                	mv	s1,a6
    80006260:	01079c63          	bne	a5,a6,80006278 <virtio_disk_rw+0x1c0>
    sleep(b, &disk.vdisk_lock);
    80006264:	85ca                	mv	a1,s2
    80006266:	854e                	mv	a0,s3
    80006268:	ffffc097          	auipc	ra,0xffffc
    8000626c:	eaa080e7          	jalr	-342(ra) # 80002112 <sleep>
  while(b->disk == 1) {
    80006270:	0049a783          	lw	a5,4(s3)
    80006274:	fe9788e3          	beq	a5,s1,80006264 <virtio_disk_rw+0x1ac>
  }

  disk.info[idx[0]].b = 0;
    80006278:	fa042903          	lw	s2,-96(s0)
    8000627c:	00290713          	addi	a4,s2,2
    80006280:	0712                	slli	a4,a4,0x4
    80006282:	0001c797          	auipc	a5,0x1c
    80006286:	97e78793          	addi	a5,a5,-1666 # 80021c00 <disk>
    8000628a:	97ba                	add	a5,a5,a4
    8000628c:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006290:	0001c997          	auipc	s3,0x1c
    80006294:	97098993          	addi	s3,s3,-1680 # 80021c00 <disk>
    80006298:	00491713          	slli	a4,s2,0x4
    8000629c:	0009b783          	ld	a5,0(s3)
    800062a0:	97ba                	add	a5,a5,a4
    800062a2:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800062a6:	854a                	mv	a0,s2
    800062a8:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800062ac:	00000097          	auipc	ra,0x0
    800062b0:	b8e080e7          	jalr	-1138(ra) # 80005e3a <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    800062b4:	8885                	andi	s1,s1,1
    800062b6:	f0ed                	bnez	s1,80006298 <virtio_disk_rw+0x1e0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    800062b8:	0001c517          	auipc	a0,0x1c
    800062bc:	a7050513          	addi	a0,a0,-1424 # 80021d28 <disk+0x128>
    800062c0:	ffffb097          	auipc	ra,0xffffb
    800062c4:	a2e080e7          	jalr	-1490(ra) # 80000cee <release>
}
    800062c8:	60e6                	ld	ra,88(sp)
    800062ca:	6446                	ld	s0,80(sp)
    800062cc:	64a6                	ld	s1,72(sp)
    800062ce:	6906                	ld	s2,64(sp)
    800062d0:	79e2                	ld	s3,56(sp)
    800062d2:	7a42                	ld	s4,48(sp)
    800062d4:	7aa2                	ld	s5,40(sp)
    800062d6:	7b02                	ld	s6,32(sp)
    800062d8:	6be2                	ld	s7,24(sp)
    800062da:	6c42                	ld	s8,16(sp)
    800062dc:	6125                	addi	sp,sp,96
    800062de:	8082                	ret

00000000800062e0 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    800062e0:	1101                	addi	sp,sp,-32
    800062e2:	ec06                	sd	ra,24(sp)
    800062e4:	e822                	sd	s0,16(sp)
    800062e6:	e426                	sd	s1,8(sp)
    800062e8:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    800062ea:	0001c497          	auipc	s1,0x1c
    800062ee:	91648493          	addi	s1,s1,-1770 # 80021c00 <disk>
    800062f2:	0001c517          	auipc	a0,0x1c
    800062f6:	a3650513          	addi	a0,a0,-1482 # 80021d28 <disk+0x128>
    800062fa:	ffffb097          	auipc	ra,0xffffb
    800062fe:	944080e7          	jalr	-1724(ra) # 80000c3e <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006302:	100017b7          	lui	a5,0x10001
    80006306:	53bc                	lw	a5,96(a5)
    80006308:	8b8d                	andi	a5,a5,3
    8000630a:	10001737          	lui	a4,0x10001
    8000630e:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    80006310:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80006314:	689c                	ld	a5,16(s1)
    80006316:	0204d703          	lhu	a4,32(s1)
    8000631a:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    8000631e:	04f70863          	beq	a4,a5,8000636e <virtio_disk_intr+0x8e>
    __sync_synchronize();
    80006322:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80006326:	6898                	ld	a4,16(s1)
    80006328:	0204d783          	lhu	a5,32(s1)
    8000632c:	8b9d                	andi	a5,a5,7
    8000632e:	078e                	slli	a5,a5,0x3
    80006330:	97ba                	add	a5,a5,a4
    80006332:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80006334:	00278713          	addi	a4,a5,2
    80006338:	0712                	slli	a4,a4,0x4
    8000633a:	9726                	add	a4,a4,s1
    8000633c:	01074703          	lbu	a4,16(a4) # 10001010 <_entry-0x6fffeff0>
    80006340:	e721                	bnez	a4,80006388 <virtio_disk_intr+0xa8>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80006342:	0789                	addi	a5,a5,2
    80006344:	0792                	slli	a5,a5,0x4
    80006346:	97a6                	add	a5,a5,s1
    80006348:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    8000634a:	00052223          	sw	zero,4(a0)
    wakeup(b);
    8000634e:	ffffc097          	auipc	ra,0xffffc
    80006352:	e28080e7          	jalr	-472(ra) # 80002176 <wakeup>

    disk.used_idx += 1;
    80006356:	0204d783          	lhu	a5,32(s1)
    8000635a:	2785                	addiw	a5,a5,1
    8000635c:	17c2                	slli	a5,a5,0x30
    8000635e:	93c1                	srli	a5,a5,0x30
    80006360:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80006364:	6898                	ld	a4,16(s1)
    80006366:	00275703          	lhu	a4,2(a4)
    8000636a:	faf71ce3          	bne	a4,a5,80006322 <virtio_disk_intr+0x42>
  }

  release(&disk.vdisk_lock);
    8000636e:	0001c517          	auipc	a0,0x1c
    80006372:	9ba50513          	addi	a0,a0,-1606 # 80021d28 <disk+0x128>
    80006376:	ffffb097          	auipc	ra,0xffffb
    8000637a:	978080e7          	jalr	-1672(ra) # 80000cee <release>
}
    8000637e:	60e2                	ld	ra,24(sp)
    80006380:	6442                	ld	s0,16(sp)
    80006382:	64a2                	ld	s1,8(sp)
    80006384:	6105                	addi	sp,sp,32
    80006386:	8082                	ret
      panic("virtio_disk_intr status");
    80006388:	00002517          	auipc	a0,0x2
    8000638c:	38850513          	addi	a0,a0,904 # 80008710 <etext+0x710>
    80006390:	ffffa097          	auipc	ra,0xffffa
    80006394:	1d0080e7          	jalr	464(ra) # 80000560 <panic>
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	slli	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	8282                	jr	t0

000000008000709c <userret>:
    8000709c:	12000073          	sfence.vma
    800070a0:	18051073          	csrw	satp,a0
    800070a4:	12000073          	sfence.vma
    800070a8:	02000537          	lui	a0,0x2000
    800070ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070ae:	0536                	slli	a0,a0,0xd
    800070b0:	02853083          	ld	ra,40(a0)
    800070b4:	03053103          	ld	sp,48(a0)
    800070b8:	03853183          	ld	gp,56(a0)
    800070bc:	04053203          	ld	tp,64(a0)
    800070c0:	04853283          	ld	t0,72(a0)
    800070c4:	05053303          	ld	t1,80(a0)
    800070c8:	05853383          	ld	t2,88(a0)
    800070cc:	7120                	ld	s0,96(a0)
    800070ce:	7524                	ld	s1,104(a0)
    800070d0:	7d2c                	ld	a1,120(a0)
    800070d2:	6150                	ld	a2,128(a0)
    800070d4:	6554                	ld	a3,136(a0)
    800070d6:	6958                	ld	a4,144(a0)
    800070d8:	6d5c                	ld	a5,152(a0)
    800070da:	0a053803          	ld	a6,160(a0)
    800070de:	0a853883          	ld	a7,168(a0)
    800070e2:	0b053903          	ld	s2,176(a0)
    800070e6:	0b853983          	ld	s3,184(a0)
    800070ea:	0c053a03          	ld	s4,192(a0)
    800070ee:	0c853a83          	ld	s5,200(a0)
    800070f2:	0d053b03          	ld	s6,208(a0)
    800070f6:	0d853b83          	ld	s7,216(a0)
    800070fa:	0e053c03          	ld	s8,224(a0)
    800070fe:	0e853c83          	ld	s9,232(a0)
    80007102:	0f053d03          	ld	s10,240(a0)
    80007106:	0f853d83          	ld	s11,248(a0)
    8000710a:	10053e03          	ld	t3,256(a0)
    8000710e:	10853e83          	ld	t4,264(a0)
    80007112:	11053f03          	ld	t5,272(a0)
    80007116:	11853f83          	ld	t6,280(a0)
    8000711a:	7928                	ld	a0,112(a0)
    8000711c:	10200073          	sret
	...
