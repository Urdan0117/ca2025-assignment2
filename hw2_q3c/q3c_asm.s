
q3c_asm.elf:     file format elf32-littleriscv


Disassembly of section .text:

00001000 <_start>:
    1000:	08000117          	auipc	sp,0x8000
    1004:	00010113          	mv	sp,sp
    1008:	00000517          	auipc	a0,0x0
    100c:	51550513          	addi	a0,a0,1301 # 151d <__bss_start>
    1010:	00000597          	auipc	a1,0x0
    1014:	51158593          	addi	a1,a1,1297 # 1521 <__bss_end>
    1018:	00b55863          	bge	a0,a1,1028 <_start+0x28>
    101c:	00052023          	sw	zero,0(a0)
    1020:	00450513          	addi	a0,a0,4
    1024:	ff5ff06f          	j	1018 <_start+0x18>
    1028:	3c8000ef          	jal	13f0 <main>
    102c:	00000513          	li	a0,0
    1030:	05d00893          	li	a7,93
    1034:	00000073          	ecall

00001038 <puts_cstr>:
    1038:	ff010113          	addi	sp,sp,-16 # 8000ff0 <__bss_end+0x7fffacf>
    103c:	00112623          	sw	ra,12(sp)
    1040:	00050593          	mv	a1,a0
    1044:	00b002b3          	add	t0,zero,a1
    1048:	0002c303          	lbu	t1,0(t0)
    104c:	00030663          	beqz	t1,1058 <puts_cstr+0x20>
    1050:	00128293          	addi	t0,t0,1
    1054:	ff5ff06f          	j	1048 <puts_cstr+0x10>
    1058:	40b28633          	sub	a2,t0,a1
    105c:	00100513          	li	a0,1
    1060:	04000893          	li	a7,64
    1064:	00000073          	ecall
    1068:	00c12083          	lw	ra,12(sp)
    106c:	01010113          	addi	sp,sp,16
    1070:	00008067          	ret

00001074 <put_hex32>:
    1074:	fe010113          	addi	sp,sp,-32
    1078:	00112e23          	sw	ra,28(sp)
    107c:	00000297          	auipc	t0,0x0
    1080:	07428293          	addi	t0,t0,116 # 10f0 <_hex>
    1084:	00800313          	li	t1,8
    1088:	03000393          	li	t2,48
    108c:	00710023          	sb	t2,0(sp)
    1090:	07800393          	li	t2,120
    1094:	007100a3          	sb	t2,1(sp)
    1098:	00050e13          	mv	t3,a0
    109c:	00900693          	li	a3,9

000010a0 <ph_lp>:
    10a0:	fff30313          	addi	t1,t1,-1
    10a4:	00231e93          	slli	t4,t1,0x2
    10a8:	01de5f33          	srl	t5,t3,t4
    10ac:	00ff7f13          	andi	t5,t5,15
    10b0:	005f0f33          	add	t5,t5,t0
    10b4:	000f4f83          	lbu	t6,0(t5)
    10b8:	40668633          	sub	a2,a3,t1
    10bc:	00c10633          	add	a2,sp,a2
    10c0:	01f60023          	sb	t6,0(a2)
    10c4:	fc031ee3          	bnez	t1,10a0 <ph_lp>
    10c8:	00a00f93          	li	t6,10
    10cc:	01f10523          	sb	t6,10(sp)
    10d0:	00100513          	li	a0,1
    10d4:	00010593          	mv	a1,sp
    10d8:	00b00613          	li	a2,11
    10dc:	04000893          	li	a7,64
    10e0:	00000073          	ecall
    10e4:	01c12083          	lw	ra,28(sp)
    10e8:	02010113          	addi	sp,sp,32
    10ec:	00008067          	ret

000010f0 <_hex>:
    10f0:	33323130          	.word	0x33323130
    10f4:	37363534          	.word	0x37363534
    10f8:	62613938          	.word	0x62613938
    10fc:	66656463          	.word	0x66656463

00001100 <mul32_u64>:
    1100:	ff010113          	addi	sp,sp,-16
    1104:	00112623          	sw	ra,12(sp)
    1108:	00000293          	li	t0,0
    110c:	00000313          	li	t1,0
    1110:	00050393          	mv	t2,a0
    1114:	00058e13          	mv	t3,a1
    1118:	02000e93          	li	t4,32
    111c:	001e7f13          	andi	t5,t3,1
    1120:	000f0863          	beqz	t5,1130 <mul32_u64+0x30>
    1124:	00730333          	add	t1,t1,t2
    1128:	00733f33          	sltu	t5,t1,t2
    112c:	01e282b3          	add	t0,t0,t5
    1130:	00139393          	slli	t2,t2,0x1
    1134:	001e5e13          	srli	t3,t3,0x1
    1138:	fffe8e93          	addi	t4,t4,-1
    113c:	fe0e90e3          	bnez	t4,111c <mul32_u64+0x1c>
    1140:	00028513          	mv	a0,t0
    1144:	00030593          	mv	a1,t1
    1148:	00c12083          	lw	ra,12(sp)
    114c:	01010113          	addi	sp,sp,16
    1150:	00008067          	ret

00001154 <shr_u64_imm>:
    1154:	00060e63          	beqz	a2,1170 <shr_u64_imm+0x1c>
    1158:	02000293          	li	t0,32
    115c:	40c28333          	sub	t1,t0,a2
    1160:	006513b3          	sll	t2,a0,t1
    1164:	00c5de33          	srl	t3,a1,a2
    1168:	01c3e533          	or	a0,t2,t3
    116c:	00008067          	ret
    1170:	00058513          	mv	a0,a1
    1174:	00008067          	ret

00001178 <mul32_shrK>:
    1178:	ff010113          	addi	sp,sp,-16
    117c:	00112623          	sw	ra,12(sp)
    1180:	00c12423          	sw	a2,8(sp)
    1184:	00050293          	mv	t0,a0
    1188:	00058313          	mv	t1,a1
    118c:	f75ff0ef          	jal	1100 <mul32_u64>
    1190:	00812603          	lw	a2,8(sp)
    1194:	fc1ff0ef          	jal	1154 <shr_u64_imm>
    1198:	00c12083          	lw	ra,12(sp)
    119c:	01010113          	addi	sp,sp,16
    11a0:	00008067          	ret

000011a4 <mul32_shrK_rnd>:
    11a4:	fec10113          	addi	sp,sp,-20
    11a8:	00112823          	sw	ra,16(sp)
    11ac:	00c12623          	sw	a2,12(sp)
    11b0:	00050293          	mv	t0,a0
    11b4:	00058313          	mv	t1,a1
    11b8:	f49ff0ef          	jal	1100 <mul32_u64>
    11bc:	00c12603          	lw	a2,12(sp)
    11c0:	fff60393          	addi	t2,a2,-1
    11c4:	00100e13          	li	t3,1
    11c8:	007e1e33          	sll	t3,t3,t2
    11cc:	01c585b3          	add	a1,a1,t3
    11d0:	01c5beb3          	sltu	t4,a1,t3
    11d4:	01d50533          	add	a0,a0,t4
    11d8:	f7dff0ef          	jal	1154 <shr_u64_imm>
    11dc:	01012083          	lw	ra,16(sp)
    11e0:	01410113          	addi	sp,sp,20
    11e4:	00008067          	ret

000011e8 <mul_q16_rnd>:
    11e8:	00100293          	li	t0,1
    11ec:	00f29293          	slli	t0,t0,0xf
    11f0:	01000393          	li	t2,16
    11f4:	0015ff13          	andi	t5,a1,1
    11f8:	000f0463          	beqz	t5,1200 <mul_q16_rnd+0x18>
    11fc:	00a282b3          	add	t0,t0,a0
    1200:	00151513          	slli	a0,a0,0x1
    1204:	0015d593          	srli	a1,a1,0x1
    1208:	fff38393          	addi	t2,t2,-1
    120c:	fe0394e3          	bnez	t2,11f4 <mul_q16_rnd+0xc>
    1210:	0102d513          	srli	a0,t0,0x10
    1214:	00008067          	ret

00001218 <clz32>:
    1218:	04050e63          	beqz	a0,1274 <.clz_zero>
    121c:	00000293          	li	t0,0
    1220:	01055313          	srli	t1,a0,0x10
    1224:	00031663          	bnez	t1,1230 <clz32+0x18>
    1228:	01028293          	addi	t0,t0,16
    122c:	01051513          	slli	a0,a0,0x10
    1230:	01855313          	srli	t1,a0,0x18
    1234:	00031663          	bnez	t1,1240 <clz32+0x28>
    1238:	00828293          	addi	t0,t0,8
    123c:	00851513          	slli	a0,a0,0x8
    1240:	01c55313          	srli	t1,a0,0x1c
    1244:	00031663          	bnez	t1,1250 <clz32+0x38>
    1248:	00428293          	addi	t0,t0,4
    124c:	00451513          	slli	a0,a0,0x4
    1250:	01e55313          	srli	t1,a0,0x1e
    1254:	00031663          	bnez	t1,1260 <clz32+0x48>
    1258:	00228293          	addi	t0,t0,2
    125c:	00251513          	slli	a0,a0,0x2
    1260:	01f55313          	srli	t1,a0,0x1f
    1264:	00031463          	bnez	t1,126c <clz32+0x54>
    1268:	00128293          	addi	t0,t0,1
    126c:	00028513          	mv	a0,t0
    1270:	00008067          	ret

00001274 <.clz_zero>:
    1274:	02000513          	li	a0,32
    1278:	00008067          	ret

0000127c <rdcycle64>:
    127c:	c8002573          	rdcycleh	a0
    1280:	c00025f3          	rdcycle	a1
    1284:	c80022f3          	rdcycleh	t0
    1288:	fe551ae3          	bne	a0,t0,127c <rdcycle64>
    128c:	00008067          	ret

00001290 <sub_u64>:
    1290:	00d5b2b3          	sltu	t0,a1,a3
    1294:	40d585b3          	sub	a1,a1,a3
    1298:	40c50533          	sub	a0,a0,a2
    129c:	40550533          	sub	a0,a0,t0
    12a0:	00008067          	ret

000012a4 <fast_rsqrt_u16>:
    12a4:	fe010113          	addi	sp,sp,-32
    12a8:	00112e23          	sw	ra,28(sp)
    12ac:	00812c23          	sw	s0,24(sp)
    12b0:	00912a23          	sw	s1,20(sp)
    12b4:	01212823          	sw	s2,16(sp)
    12b8:	01312623          	sw	s3,12(sp)
    12bc:	00050413          	mv	s0,a0
    12c0:	10040863          	beqz	s0,13d0 <.rsqrt_ret0>
    12c4:	00100f13          	li	t5,1
    12c8:	11e40063          	beq	s0,t5,13c8 <.rsqrt_one>
    12cc:	00040513          	mv	a0,s0
    12d0:	f49ff0ef          	jal	1218 <clz32>
    12d4:	01f00293          	li	t0,31
    12d8:	40a284b3          	sub	s1,t0,a0
    12dc:	00000317          	auipc	t1,0x0
    12e0:	1c830313          	addi	t1,t1,456 # 14a4 <rsqrt_table>
    12e4:	00149393          	slli	t2,s1,0x1
    12e8:	00730e33          	add	t3,t1,t2
    12ec:	000e5903          	lhu	s2,0(t3)
    12f0:	01f00e93          	li	t4,31
    12f4:	01d48863          	beq	s1,t4,1304 <fast_rsqrt_u16+0x60>
    12f8:	002e0e13          	addi	t3,t3,2
    12fc:	000e5983          	lhu	s3,0(t3)
    1300:	0080006f          	j	1308 <fast_rsqrt_u16+0x64>
    1304:	00090993          	mv	s3,s2
    1308:	41390f33          	sub	t5,s2,s3
    130c:	00100f93          	li	t6,1
    1310:	009f9fb3          	sll	t6,t6,s1
    1314:	41f40fb3          	sub	t6,s0,t6
    1318:	010fd293          	srli	t0,t6,0x10
    131c:	010f9313          	slli	t1,t6,0x10
    1320:	00028513          	mv	a0,t0
    1324:	00030593          	mv	a1,t1
    1328:	00048613          	mv	a2,s1
    132c:	e29ff0ef          	jal	1154 <shr_u64_imm>
    1330:	00050393          	mv	t2,a0
    1334:	000f0513          	mv	a0,t5
    1338:	00038593          	mv	a1,t2
    133c:	eadff0ef          	jal	11e8 <mul_q16_rnd>
    1340:	40a90933          	sub	s2,s2,a0
    1344:	00090463          	beqz	s2,134c <fast_rsqrt_u16+0xa8>
    1348:	0080006f          	j	1350 <fast_rsqrt_u16+0xac>
    134c:	00100913          	li	s2,1
    1350:	00200f93          	li	t6,2

00001354 <.nr_loop>:
    1354:	00090513          	mv	a0,s2
    1358:	00090593          	mv	a1,s2
    135c:	01000613          	li	a2,16
    1360:	e19ff0ef          	jal	1178 <mul32_shrK>
    1364:	00050293          	mv	t0,a0
    1368:	00040513          	mv	a0,s0
    136c:	00028593          	mv	a1,t0
    1370:	00000613          	li	a2,0
    1374:	e05ff0ef          	jal	1178 <mul32_shrK>
    1378:	00050313          	mv	t1,a0
    137c:	02030c63          	beqz	t1,13b4 <.nr_done>
    1380:	00300393          	li	t2,3
    1384:	01039393          	slli	t2,t2,0x10
    1388:	406383b3          	sub	t2,t2,t1
    138c:	00090513          	mv	a0,s2
    1390:	00038593          	mv	a1,t2
    1394:	01100613          	li	a2,17
    1398:	e0dff0ef          	jal	11a4 <mul32_shrK_rnd>
    139c:	00050913          	mv	s2,a0
    13a0:	00090463          	beqz	s2,13a8 <.nr_loop+0x54>
    13a4:	0080006f          	j	13ac <.nr_loop+0x58>
    13a8:	00100913          	li	s2,1
    13ac:	ffff8f93          	addi	t6,t6,-1
    13b0:	fa0f92e3          	bnez	t6,1354 <.nr_loop>

000013b4 <.nr_done>:
    13b4:	00090513          	mv	a0,s2
    13b8:	00050463          	beqz	a0,13c0 <.rsqrt_set_min1>
    13bc:	0180006f          	j	13d4 <.rsqrt_ep>

000013c0 <.rsqrt_set_min1>:
    13c0:	00100513          	li	a0,1
    13c4:	0100006f          	j	13d4 <.rsqrt_ep>

000013c8 <.rsqrt_one>:
    13c8:	00010537          	lui	a0,0x10
    13cc:	0080006f          	j	13d4 <.rsqrt_ep>

000013d0 <.rsqrt_ret0>:
    13d0:	00000513          	li	a0,0

000013d4 <.rsqrt_ep>:
    13d4:	00c12983          	lw	s3,12(sp)
    13d8:	01012903          	lw	s2,16(sp)
    13dc:	01412483          	lw	s1,20(sp)
    13e0:	01812403          	lw	s0,24(sp)
    13e4:	01c12083          	lw	ra,28(sp)
    13e8:	02010113          	addi	sp,sp,32
    13ec:	00008067          	ret

000013f0 <main>:
    13f0:	00000517          	auipc	a0,0x0
    13f4:	10550513          	addi	a0,a0,261 # 14f5 <banner>
    13f8:	c41ff0ef          	jal	1038 <puts_cstr>
    13fc:	00100513          	li	a0,1
    1400:	ea5ff0ef          	jal	12a4 <fast_rsqrt_u16>
    1404:	c71ff0ef          	jal	1074 <put_hex32>
    1408:	01000513          	li	a0,16
    140c:	e99ff0ef          	jal	12a4 <fast_rsqrt_u16>
    1410:	c65ff0ef          	jal	1074 <put_hex32>
    1414:	01400513          	li	a0,20
    1418:	e8dff0ef          	jal	12a4 <fast_rsqrt_u16>
    141c:	c59ff0ef          	jal	1074 <put_hex32>
    1420:	e5dff0ef          	jal	127c <rdcycle64>
    1424:	00050413          	mv	s0,a0
    1428:	00058493          	mv	s1,a1
    142c:	01400513          	li	a0,20
    1430:	e75ff0ef          	jal	12a4 <fast_rsqrt_u16>
    1434:	e49ff0ef          	jal	127c <rdcycle64>
    1438:	00040613          	mv	a2,s0
    143c:	00048693          	mv	a3,s1
    1440:	e51ff0ef          	jal	1290 <sub_u64>
    1444:	01400513          	li	a0,20
    1448:	e5dff0ef          	jal	12a4 <fast_rsqrt_u16>
    144c:	00050913          	mv	s2,a0
    1450:	e2dff0ef          	jal	127c <rdcycle64>
    1454:	00040613          	mv	a2,s0
    1458:	00048693          	mv	a3,s1
    145c:	e35ff0ef          	jal	1290 <sub_u64>
    1460:	00050993          	mv	s3,a0
    1464:	00058a13          	mv	s4,a1
    1468:	00090513          	mv	a0,s2
    146c:	c09ff0ef          	jal	1074 <put_hex32>
    1470:	00000517          	auipc	a0,0x0
    1474:	07450513          	addi	a0,a0,116 # 14e4 <msg_cycles>
    1478:	bc1ff0ef          	jal	1038 <puts_cstr>
    147c:	00098513          	mv	a0,s3
    1480:	bf5ff0ef          	jal	1074 <put_hex32>
    1484:	000a0513          	mv	a0,s4
    1488:	bedff0ef          	jal	1074 <put_hex32>
    148c:	fff00513          	li	a0,-1
    1490:	e15ff0ef          	jal	12a4 <fast_rsqrt_u16>
    1494:	be1ff0ef          	jal	1074 <put_hex32>
    1498:	00000513          	li	a0,0
    149c:	05d00893          	li	a7,93
    14a0:	00000073          	ecall

000014a4 <rsqrt_table>:
    14a4:	ffff                	.insn	2, 0xffff
    14a6:	b505                	.insn	2, 0xb505
    14a8:	8000                	.insn	2, 0x8000
    14aa:	5a82                	.insn	2, 0x5a82
    14ac:	4000                	.insn	2, 0x4000
    14ae:	2d41                	.insn	2, 0x2d41
    14b0:	2000                	.insn	2, 0x2000
    14b2:	16a1                	.insn	2, 0x16a1
    14b4:	1000                	.insn	2, 0x1000
    14b6:	0b50                	.insn	2, 0x0b50
    14b8:	0800                	.insn	2, 0x0800
    14ba:	05a8                	.insn	2, 0x05a8
    14bc:	0400                	.insn	2, 0x0400
    14be:	02d4                	.insn	2, 0x02d4
    14c0:	0200                	.insn	2, 0x0200
    14c2:	016a                	.insn	2, 0x016a
    14c4:	0100                	.insn	2, 0x0100
    14c6:	00b5                	.insn	2, 0x00b5
    14c8:	0080                	.insn	2, 0x0080
    14ca:	005a                	.insn	2, 0x005a
    14cc:	0040                	.insn	2, 0x0040
    14ce:	002d                	.insn	2, 0x002d
    14d0:	0020                	.insn	2, 0x0020
    14d2:	00100017          	auipc	zero,0x100
    14d6:	0008000b          	.insn	4, 0x0008000b
    14da:	0006                	.insn	2, 0x0006
    14dc:	0004                	.insn	2, 0x0004
    14de:	00020003          	lb	zero,0(tp) # 0 <_start-0x1000>
    14e2:	0001                	.insn	2, 0x0001
