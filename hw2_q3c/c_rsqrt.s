00001108 <fast_rsqrt_u16>:
    1108:	fd010113          	addi	sp,sp,-48
    110c:	02812423          	sw	s0,40(sp)
    1110:	02112623          	sw	ra,44(sp)
    1114:	02912223          	sw	s1,36(sp)
    1118:	03212023          	sw	s2,32(sp)
    111c:	01312e23          	sw	s3,28(sp)
    1120:	01412c23          	sw	s4,24(sp)
    1124:	01512a23          	sw	s5,20(sp)
    1128:	00000413          	li	s0,0
    112c:	1c050063          	beqz	a0,12ec <fast_rsqrt_u16+0x1e4>
    1130:	000107b7          	lui	a5,0x10
    1134:	00100713          	li	a4,1
    1138:	00050493          	mv	s1,a0
    113c:	00078413          	mv	s0,a5
    1140:	1ae50663          	beq	a0,a4,12ec <fast_rsqrt_u16+0x1e4>
    1144:	18f57063          	bgeu	a0,a5,12c4 <fast_rsqrt_u16+0x1bc>
    1148:	01051713          	slli	a4,a0,0x10
    114c:	01000793          	li	a5,16
    1150:	010006b7          	lui	a3,0x1000
    1154:	00d77663          	bgeu	a4,a3,1160 <fast_rsqrt_u16+0x58>
    1158:	00878793          	addi	a5,a5,8 # 10008 <__bss_end+0xeba3>
    115c:	00871713          	slli	a4,a4,0x8
    1160:	100006b7          	lui	a3,0x10000
    1164:	00d77663          	bgeu	a4,a3,1170 <fast_rsqrt_u16+0x68>
    1168:	00478793          	addi	a5,a5,4
    116c:	00471713          	slli	a4,a4,0x4
    1170:	400006b7          	lui	a3,0x40000
    1174:	00d77663          	bgeu	a4,a3,1180 <fast_rsqrt_u16+0x78>
    1178:	00278793          	addi	a5,a5,2
    117c:	00271713          	slli	a4,a4,0x2
    1180:	01f00613          	li	a2,31
    1184:	14074663          	bltz	a4,12d0 <fast_rsqrt_u16+0x1c8>
    1188:	00178793          	addi	a5,a5,1
    118c:	40f606b3          	sub	a3,a2,a5
    1190:	00001737          	lui	a4,0x1
    1194:	3d870713          	addi	a4,a4,984 # 13d8 <HEXTAB>
    1198:	00169613          	slli	a2,a3,0x1
    119c:	00c70633          	add	a2,a4,a2
    11a0:	01065903          	lhu	s2,16(a2)
    11a4:	02000613          	li	a2,32
    11a8:	40f60633          	sub	a2,a2,a5
    11ac:	00161613          	slli	a2,a2,0x1
    11b0:	00c70733          	add	a4,a4,a2
    11b4:	01075503          	lhu	a0,16(a4)
    11b8:	00100713          	li	a4,1
    11bc:	00d71733          	sll	a4,a4,a3
    11c0:	40e48733          	sub	a4,s1,a4
    11c4:	01071593          	slli	a1,a4,0x10
    11c8:	00068c63          	beqz	a3,11e0 <fast_rsqrt_u16+0xd8>
    11cc:	01075713          	srli	a4,a4,0x10
    11d0:	00178793          	addi	a5,a5,1
    11d4:	00f71733          	sll	a4,a4,a5
    11d8:	00d5d5b3          	srl	a1,a1,a3
    11dc:	00b765b3          	or	a1,a4,a1
    11e0:	00c10693          	addi	a3,sp,12
    11e4:	00810613          	addi	a2,sp,8
    11e8:	40a90533          	sub	a0,s2,a0
    11ec:	eb5ff0ef          	jal	10a0 <mul32_u64>
    11f0:	00c12783          	lw	a5,12(sp)
    11f4:	00008737          	lui	a4,0x8
    11f8:	00e78733          	add	a4,a5,a4
    11fc:	00f77863          	bgeu	a4,a5,120c <fast_rsqrt_u16+0x104>
    1200:	00812783          	lw	a5,8(sp)
    1204:	00178793          	addi	a5,a5,1
    1208:	00f12423          	sw	a5,8(sp)
    120c:	00812783          	lw	a5,8(sp)
    1210:	01075713          	srli	a4,a4,0x10
    1214:	01079793          	slli	a5,a5,0x10
    1218:	00e7e7b3          	or	a5,a5,a4
    121c:	40f90433          	sub	s0,s2,a5
    1220:	00f91463          	bne	s2,a5,1228 <fast_rsqrt_u16+0x120>
    1224:	00100413          	li	s0,1
    1228:	00200913          	li	s2,2
    122c:	000309b7          	lui	s3,0x30
    1230:	00010a37          	lui	s4,0x10
    1234:	00100a93          	li	s5,1
    1238:	00c10693          	addi	a3,sp,12
    123c:	00810613          	addi	a2,sp,8
    1240:	00040593          	mv	a1,s0
    1244:	00040513          	mv	a0,s0
    1248:	e59ff0ef          	jal	10a0 <mul32_u64>
    124c:	00812783          	lw	a5,8(sp)
    1250:	00e15583          	lhu	a1,14(sp)
    1254:	00c10693          	addi	a3,sp,12
    1258:	01079793          	slli	a5,a5,0x10
    125c:	00b7e5b3          	or	a1,a5,a1
    1260:	00810613          	addi	a2,sp,8
    1264:	00048513          	mv	a0,s1
    1268:	e39ff0ef          	jal	10a0 <mul32_u64>
    126c:	00c12583          	lw	a1,12(sp)
    1270:	06058e63          	beqz	a1,12ec <fast_rsqrt_u16+0x1e4>
    1274:	00c10693          	addi	a3,sp,12
    1278:	00810613          	addi	a2,sp,8
    127c:	40b985b3          	sub	a1,s3,a1
    1280:	00040513          	mv	a0,s0
    1284:	e1dff0ef          	jal	10a0 <mul32_u64>
    1288:	00c12703          	lw	a4,12(sp)
    128c:	014707b3          	add	a5,a4,s4
    1290:	00e7f863          	bgeu	a5,a4,12a0 <fast_rsqrt_u16+0x198>
    1294:	00812703          	lw	a4,8(sp)
    1298:	00170713          	addi	a4,a4,1 # 8001 <__bss_end+0x6b9c>
    129c:	00e12423          	sw	a4,8(sp)
    12a0:	00812403          	lw	s0,8(sp)
    12a4:	0117d793          	srli	a5,a5,0x11
    12a8:	00f41413          	slli	s0,s0,0xf
    12ac:	00f46433          	or	s0,s0,a5
    12b0:	00041463          	bnez	s0,12b8 <fast_rsqrt_u16+0x1b0>
    12b4:	00100413          	li	s0,1
    12b8:	03590a63          	beq	s2,s5,12ec <fast_rsqrt_u16+0x1e4>
    12bc:	00100913          	li	s2,1
    12c0:	f79ff06f          	j	1238 <fast_rsqrt_u16+0x130>
    12c4:	00050713          	mv	a4,a0
    12c8:	00000793          	li	a5,0
    12cc:	e85ff06f          	j	1150 <fast_rsqrt_u16+0x48>
    12d0:	40f606b3          	sub	a3,a2,a5
    12d4:	eac69ee3          	bne	a3,a2,1190 <fast_rsqrt_u16+0x88>
    12d8:	00100513          	li	a0,1
    12dc:	00000793          	li	a5,0
    12e0:	00050913          	mv	s2,a0
    12e4:	80000737          	lui	a4,0x80000
    12e8:	ed9ff06f          	j	11c0 <fast_rsqrt_u16+0xb8>
    12ec:	02c12083          	lw	ra,44(sp)
    12f0:	00040513          	mv	a0,s0
    12f4:	02812403          	lw	s0,40(sp)
    12f8:	02412483          	lw	s1,36(sp)
    12fc:	02012903          	lw	s2,32(sp)
    1300:	01c12983          	lw	s3,28(sp)
    1304:	01812a03          	lw	s4,24(sp)
    1308:	01412a83          	lw	s5,20(sp)
    130c:	03010113          	addi	sp,sp,48
    1310:	00008067          	ret

