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

