# Informe de pruebas de anotación LLM — 2026

**Proyecto:** Sociología en los medios  
**Unidad de análisis:** documento periodístico  
**Modelos:** dos modelos independientes con el mismo prompt y esquema  
**Esquema detectado:** anotacion_v2  
**Estado:** prueba técnica; no es un piloto metodológico ni un resultado final

## Resumen ejecutivo

Se analizaron **284 documentos** con **568 respuestas** (dos por documento). Las respuestas registradas como válidas fueron **8/568**; las restantes (560) requieren corrección del prompt o quedan excluidas del análisis consensual.

Con el umbral de coherencia configurado, **3 de 284 documentos** quedan habilitados para análisis consensual automático.

## Acuerdo automático por variable

| Variable | Acuerdos | Desacuerdos o faltantes | Acuerdo |
|---|---:|---:|---:|
| centralidad_sociologia | 1 de 4 | 3 | 25.0% |
| tipo_mencion | 3 de 4 | 1 | 75.0% |
| rol_persona | 2 de 4 | 2 | 50.0% |
| tema_noticia | 4 de 4 | 0 | 100.0% |

### Lectura del acuerdo

- El acuerdo se calcula por variable y solo entre pares válidos.
- Los porcentajes por variable usan únicamente pares donde ambos modelos produjeron respuestas válidas.
- Los desacuerdos se conservan: no se promedian ni se resuelven automáticamente.
- El acuerdo entre modelos indica una condición de uso analítico, no una verdad.

## Estado de los documentos

| Documento | Medio | Fecha | Análisis consensual | Variables principales |
|---|---|---|---|---|
| 142e2e3dbc57a7a3 | www.ambito.com | 2026-05-19 | Sí | Acuerdo suficiente |
| b8f588f18523c111 | www.cronica.com.ar | 2026-07-28 | Sí | Acuerdo suficiente |
| bbbbf4e822bb75db | www.perfil.com | 2026-06-11 | Sí | Acuerdo suficiente |
| 27fa7c8b7d0a94b5 | perfil.com | 2026-10-31 | No | Revisar |
| d215e1802e72b21a | tn.com.ar | 2026-07-09 | No | Revisar |
| 1fca1d90fd0cf4f7 | tn.com.ar | 2026-07-14 | No | Revisar |
| 4e708b62e4253dd7 | tn.com.ar | 2026-08-18 | No | Revisar |
| 2d9dffd8546ef4b5 | tn.com.ar | 2026-09-10 | No | Revisar |
| 874e9a80e59a2cb3 | tn.com.ar | 2026-10-07 | No | Revisar |
| be601ba4c2e5dcc3 | tn.com.ar | 2026-10-17 | No | Revisar |
| 902e9535c5e0c1fd | tn.com.ar | 2026-11-04 | No | Revisar |
| 6a98127e058af84a | www.ambito.com | 2026-01-14 | No | Revisar |
| 26f573d734f109b9 | www.ambito.com | 2026-01-21 | No | Revisar |
| be0e3d6eaf4a3f46 | www.ambito.com | 2026-02-03 | No | Revisar |
| 48d4c559f63e3627 | www.ambito.com | 2026-02-21 | No | Revisar |
| cf75166a3ce44bec | www.ambito.com | 2026-02-21 | No | Revisar |
| cef1d26073097f12 | www.ambito.com | 2026-03-04 | No | Revisar |
| 5297c525de9638df | www.ambito.com | 2026-03-31 | No | Revisar |
| 1cd96f92027ba795 | www.ambito.com | 2026-04-14 | No | Revisar |
| 0f6c9cf5edcd094a | www.ambito.com | 2026-06-02 | No | Revisar |
| f56649b46f92937e | www.ambito.com | 2026-07-03 | No | Revisar |
| 4f27bb7abdcb4f78 | www.ambito.com | 2026-08-12 | No | Revisar |
| 45ee07b5e7bd14b8 | www.ambito.com | 2026-08-18 | No | Revisar |
| 662193c3ceb4e12f | www.ambito.com | 2026-09-29 | No | Revisar |
| bc5c8b1c5b04e762 | www.ambito.com | 2026-10-18 | No | Revisar |
| a96fdfbfca253ec9 | www.ambito.com | 2026-11-01 | No | Revisar |
| 3d689d2745aaee3e | www.clarin.com | 2026-01-15 | No | Revisar |
| 067f0e93b167d9a6 | www.clarin.com | 2026-01-19 | No | Revisar |
| 514bc2dd49b33ad0 | www.clarin.com | 2026-01-21 | No | Revisar |
| 9571588fa375bbc7 | www.clarin.com | 2026-02-13 | No | Revisar |
| 31809c76fd6250b6 | www.clarin.com | 2026-02-23 | No | Revisar |
| 590ea726c3b83995 | www.clarin.com | 2026-02-23 | No | Revisar |
| 923bc0a8bddb4836 | www.clarin.com | 2026-02-26 | No | Revisar |
| a3c6dccce216dec5 | www.clarin.com | 2026-02-28 | No | Revisar |
| 5567072eca9aaa87 | www.clarin.com | 2026-03-02 | No | Revisar |
| 3f4a333c11fda539 | www.clarin.com | 2026-03-06 | No | Revisar |
| a0a88f73fc48c949 | www.clarin.com | 2026-03-25 | No | Revisar |
| ae11e8481529df2c | www.clarin.com | 2026-04-13 | No | Revisar |
| b78efd6e4853c601 | www.clarin.com | 2026-04-15 | No | Revisar |
| 19c7bd3c21d54a8a | www.clarin.com | 2026-05-11 | No | Revisar |
| c140e4aba101b771 | www.clarin.com | 2026-06-01 | No | Revisar |
| 2389bf6fc977b89a | www.clarin.com | 2026-06-09 | No | Revisar |
| 5d692c4d8b435707 | www.clarin.com | 2026-06-12 | No | Revisar |
| fd373c508e1b143b | www.clarin.com | 2026-06-19 | No | Revisar |
| 0fc3966f2e71cca3 | www.clarin.com | 2026-07-27 | No | Revisar |
| cd835409b4865edd | www.clarin.com | 2026-07-28 | No | Revisar |
| c6620d1036c24018 | www.clarin.com | 2026-08-11 | No | Revisar |
| c5b51f5408d6578b | www.clarin.com | 2026-09-06 | No | Revisar |
| 2b63fc0035994d0a | www.clarin.com | 2026-09-09 | No | Revisar |
| ae8ad190f494e6f1 | www.clarin.com | 2026-09-11 | No | Revisar |
| 6c877f899b15fe80 | www.clarin.com | 2026-09-22 | No | Revisar |
| 092261a663f274cf | www.clarin.com | 2026-10-01 | No | Revisar |
| 697015144a469061 | www.clarin.com | 2026-10-01 | No | Revisar |
| 57d1625fe30d298f | www.clarin.com | 2026-11-07 | No | Revisar |
| 95c5a3a41806d0af | www.cronica.com.ar | 2026-07-14 | No | Revisar |
| 90fab3207b2a6b1e | www.cronica.com.ar | 2026-07-24 | No | Revisar |
| 2876351ff36e3c0c | www.cronica.com.ar | 2026-08-04 | No | Revisar |
| bf81221ceaf4ef31 | www.cronica.com.ar | 2026-08-08 | No | Revisar |
| 120dfa25184bafeb | www.cronica.com.ar | 2026-08-23 | No | Revisar |
| a0e5963c05e6ff52 | www.cronica.com.ar | 2026-08-27 | No | Revisar |
| 04a1383f56ba1c56 | www.cronica.com.ar | 2026-08-28 | No | Revisar |
| a41bbc27fe91b6d9 | www.cronica.com.ar | 2026-10-27 | No | Revisar |
| e18103d71b80950e | www.cronica.com.ar | 2026-10-27 | No | Revisar |
| ef8df2a2686e97fd | www.cronica.com.ar | 2026-10-27 | No | Revisar |
| fdb379cd426cf071 | www.cronica.com.ar | 2026-11-05 | No | Revisar |
| d0b5e764a61de24d | www.cronista.com | 2026-03-14 | No | Revisar |
| 54fb52ed4c1b5b5a | www.cronista.com | 2026-03-25 | No | Revisar |
| a2f7fbcf9ccd4d7d | www.cronista.com | 2026-04-11 | No | Revisar |
| 93e2504c1dbd82e8 | www.cronista.com | 2026-05-03 | No | Revisar |
| 19953cbf36b84a8d | www.cronista.com | 2026-05-27 | No | Revisar |
| 2065aea54521bacc | www.cronista.com | 2026-06-16 | No | Revisar |
| 73825dbb9a9220a0 | www.cronista.com | 2026-06-18 | No | Revisar |
| d74b2e8092cf321d | www.cronista.com | 2026-07-16 | No | Revisar |
| 372bec900c413dd5 | www.cronista.com | 2026-08-09 | No | Revisar |
| 4376588b6e55d6a5 | www.cronista.com | 2026-09-05 | No | Revisar |
| a5233542a716e23d | www.cronista.com | 2026-09-13 | No | Revisar |
| f4964fb88270e405 | www.cronista.com | 2026-10-02 | No | Revisar |
| 170aca1c44f2b39b | www.diariodecuyo.com.ar | 2026-07-20 | No | Revisar |
| 0355320486276fe2 | www.diariodecuyo.com.ar | 2026-08-16 | No | Revisar |
| 9a47b9cdff8149f0 | www.diariodecuyo.com.ar | 2026-09-03 | No | Revisar |
| e4337f00baa1dffa | www.diariodecuyo.com.ar | 2026-09-20 | No | Revisar |
| 0069a22b07cf8b53 | www.diariodecuyo.com.ar | 2026-09-27 | No | Revisar |
| 6fa8b21b2073cb2f | www.diariodecuyo.com.ar | 2026-10-11 | No | Revisar |
| 7b85138f27ca56ac | www.diariodecuyo.com.ar | 2026-10-25 | No | Revisar |
| a4681fc07ace3407 | www.diariodecuyo.com.ar | 2026-11-03 | No | Revisar |
| 782889d003ba10d6 | www.eldestapeweb.com | 2026-07-10 | No | Revisar |
| d5c33e5fbe78c85f | www.eldestapeweb.com | 2026-07-22 | No | Revisar |
| 2c2ee1db64b9ddf6 | www.eldestapeweb.com | 2026-07-29 | No | Revisar |
| 22f7c54b369fa053 | www.eldestapeweb.com | 2026-08-03 | No | Revisar |
| 749a16a87d5fdd53 | www.eldestapeweb.com | 2026-09-30 | No | Revisar |
| 6f7aa9964aca056c | www.eldestapeweb.com | 2026-10-08 | No | Revisar |
| 8238df5bb5f8bd22 | www.eldestapeweb.com | 2026-11-03 | No | Revisar |
| b18eb8aeff3c021d | www.eldia.com | 2026-07-19 | No | Revisar |
| f792444918e7cb89 | www.eldia.com | 2026-08-13 | No | Revisar |
| d056d03254c47a8a | www.eldia.com | 2026-09-09 | No | Revisar |
| ba025ab8c3c6abf6 | www.eldia.com | 2026-10-20 | No | Revisar |
| c6e457926af6b3d9 | www.elliberal.com.ar | 2026-07-26 | No | Revisar |
| e60a6f75c1046f34 | www.elliberal.com.ar | 2026-08-26 | No | Revisar |
| 276854891d456741 | www.elliberal.com.ar | 2026-09-30 | No | Revisar |
| 0fb71853e2a928d3 | www.elliberal.com.ar | 2026-10-06 | No | Revisar |
| e05423381a3a923d | www.elliberal.com.ar | 2026-11-08 | No | Revisar |
| 532e69afce15b226 | www.ellitoral.com | 2026-07-23 | No | Revisar |
| b7086421ad968e53 | www.ellitoral.com | 2026-08-30 | No | Revisar |
| 4e0496e54186c9d9 | www.ellitoral.com | 2026-09-02 | No | Revisar |
| 35f0dcbca0f91840 | www.ellitoral.com | 2026-10-08 | No | Revisar |
| 8b7a325831e67be9 | www.ellitoral.com | 2026-11-03 | No | Revisar |
| ffaddcee83ef41da | www.elonce.com | 2026-07-28 | No | Revisar |
| 29c2b37ee00c3a79 | www.elonce.com | 2026-09-17 | No | Revisar |
| d38812a3e4713018 | www.elonce.com | 2026-10-13 | No | Revisar |
| a7e645f46a211f05 | www.elterritorio.com.ar | 2026-07-26 | No | Revisar |
| 834d432e978ff4b6 | www.elterritorio.com.ar | 2026-08-02 | No | Revisar |
| 3e7cf15f3cb3597c | www.elterritorio.com.ar | 2026-09-16 | No | Revisar |
| 8a0f0a250db58c43 | www.elterritorio.com.ar | 2026-10-30 | No | Revisar |
| e1c3918d793928c7 | www.eltribuno.com | 2026-07-26 | No | Revisar |
| a8f2e75973878052 | www.eltribuno.com | 2026-08-14 | No | Revisar |
| ac6554ca06890d6a | www.eltribuno.com | 2026-08-30 | No | Revisar |
| fe0c9007280dc3e9 | www.eltribuno.com | 2026-09-27 | No | Revisar |
| affb99e4ae173373 | www.eltribuno.com | 2026-10-09 | No | Revisar |
| f771e672afabb54e | www.eltribuno.com | 2026-10-10 | No | Revisar |
| 261976e15c27edc0 | www.eltribuno.com | 2026-10-26 | No | Revisar |
| 125e3528c9e2055b | www.infobae.com | 2026-01-16 | No | Revisar |
| b2016993e563a8a9 | www.infobae.com | 2026-01-20 | No | Revisar |
| d481eecf8d2b35cd | www.infobae.com | 2026-01-23 | No | Revisar |
| 2bfb9365ca0d90ea | www.infobae.com | 2026-02-02 | No | Revisar |
| fbefb15285aa261f | www.infobae.com | 2026-02-04 | No | Revisar |
| bc9354b70b089462 | www.infobae.com | 2026-02-16 | No | Revisar |
| 026c0b88a3b5ee1f | www.infobae.com | 2026-02-24 | No | Revisar |
| 7d034821b3fafdac | www.infobae.com | 2026-03-22 | No | Revisar |
| 405052d4fc17ffc6 | www.infobae.com | 2026-03-25 | No | Revisar |
| 4208ec9bbc9e927d | www.infobae.com | 2026-03-28 | No | Revisar |
| 80b5d51c145f905d | www.infobae.com | 2026-04-07 | No | Revisar |
| 9efc3c25854c479d | www.infobae.com | 2026-04-09 | No | Revisar |
| 5ace94a1550f07c5 | www.infobae.com | 2026-04-12 | No | Revisar |
| 6875a958abadfba5 | www.infobae.com | 2026-04-13 | No | Revisar |
| 4fff6662a71ba15d | www.infobae.com | 2026-04-16 | No | Revisar |
| c5ce8755e8a201ab | www.infobae.com | 2026-04-26 | No | Revisar |
| 6900d94cf30fa002 | www.infobae.com | 2026-04-28 | No | Revisar |
| 8b7fe8762aead18d | www.infobae.com | 2026-05-04 | No | Revisar |
| e5bd0bc398076d3a | www.infobae.com | 2026-05-04 | No | Revisar |
| 08f61c24f7cb6cbf | www.infobae.com | 2026-05-06 | No | Revisar |
| 458156d17d2a529f | www.infobae.com | 2026-05-07 | No | Revisar |
| 92a7af46e535fb97 | www.infobae.com | 2026-05-07 | No | Revisar |
| 0c69b48181fbd07a | www.infobae.com | 2026-05-20 | No | Revisar |
| 6aca7bad7bcb30f9 | www.infobae.com | 2026-05-25 | No | Revisar |
| 9e3837dbad6a163b | www.infobae.com | 2026-05-28 | No | Revisar |
| ba17132b34dc5657 | www.infobae.com | 2026-06-14 | No | Revisar |
| bcf3f32b3aa29f75 | www.infobae.com | 2026-07-08 | No | Revisar |
| 4ff8bb83d7e19cf8 | www.infobae.com | 2026-07-22 | No | Revisar |
| ae374ccde0c7cd9a | www.infobae.com | 2026-07-29 | No | Revisar |
| 4d88414106492ceb | www.infobae.com | 2026-08-06 | No | Revisar |
| f464b7f7fddcf9f9 | www.infobae.com | 2026-09-30 | No | Revisar |
| 3019e928538a48ba | www.infobae.com | 2026-10-04 | No | Revisar |
| 46b296e545fb6a83 | www.infobae.com | 2026-10-15 | No | Revisar |
| fe6488d67e268eed | www.infobae.com | 2026-10-18 | No | Revisar |
| 0667e606669a88e9 | www.infobae.com | 2026-10-22 | No | Revisar |
| c6d9d87d40385960 | www.infobae.com | 2026-10-25 | No | Revisar |
| fb18b4960033055b | www.infobae.com | 2026-10-25 | No | Revisar |
| d89a640f3a76f386 | www.infobae.com | 2026-11-06 | No | Revisar |
| 0a7eb5470c04f250 | www.infobae.com | 2026-11-09 | No | Revisar |
| ad16f2f29dba559f | www.iprofesional.com | 2026-02-10 | No | Revisar |
| 46442d6c19e00e64 | www.iprofesional.com | 2026-02-19 | No | Revisar |
| abab295c78ab76dc | www.iprofesional.com | 2026-03-31 | No | Revisar |
| 0cfba30f72bbec1b | www.iprofesional.com | 2026-04-15 | No | Revisar |
| e01da5f2ffb1a28f | www.iprofesional.com | 2026-06-24 | No | Revisar |
| fe594567c22f8ae5 | www.iprofesional.com | 2026-07-11 | No | Revisar |
| 76bdd00ae4cfda9d | www.iprofesional.com | 2026-08-19 | No | Revisar |
| 4a691527cf126e18 | www.iprofesional.com | 2026-10-13 | No | Revisar |
| a7f4687ddf77f12e | www.lacapital.com.ar | 2026-07-24 | No | Revisar |
| 606e0b3bc05ffee2 | www.lacapital.com.ar | 2026-08-06 | No | Revisar |
| 9aa47089052f8b2a | www.lacapital.com.ar | 2026-09-13 | No | Revisar |
| 876f0f9c0515b320 | www.lacapital.com.ar | 2026-10-20 | No | Revisar |
| 31d0484df738dffa | www.lagaceta.com.ar | 2026-07-17 | No | Revisar |
| 852752680855691e | www.lagaceta.com.ar | 2026-07-19 | No | Revisar |
| 2ebf2c782b329352 | www.lagaceta.com.ar | 2026-08-25 | No | Revisar |
| 9ceba4b6acd60707 | www.lagaceta.com.ar | 2026-09-01 | No | Revisar |
| 1eb27e8883bcf12d | www.lagaceta.com.ar | 2026-10-18 | No | Revisar |
| 7d4a4dc36752ff53 | www.lagaceta.com.ar | 2026-11-10 | No | Revisar |
| f4dc794efd734fe5 | www.lanacion.com.ar | 2026-01-10 | No | Revisar |
| 9bcb4030e7e99bb9 | www.lanacion.com.ar | 2026-01-14 | No | Revisar |
| a3eb69693b25a678 | www.lanacion.com.ar | 2026-01-20 | No | Revisar |
| 0c7eb693cb6468fd | www.lanacion.com.ar | 2026-02-01 | No | Revisar |
| 52d2c6bfb87557d6 | www.lanacion.com.ar | 2026-02-25 | No | Revisar |
| aef653386584a6b2 | www.lanacion.com.ar | 2026-02-27 | No | Revisar |
| 509a44d8d0354131 | www.lanacion.com.ar | 2026-03-03 | No | Revisar |
| 05ffddc741bc73a5 | www.lanacion.com.ar | 2026-03-09 | No | Revisar |
| 25a039df72f485e9 | www.lanacion.com.ar | 2026-03-14 | No | Revisar |
| a150dbbffd022522 | www.lanacion.com.ar | 2026-04-04 | No | Revisar |
| 44d0c5f1a3792afa | www.lanacion.com.ar | 2026-05-04 | No | Revisar |
| f14ef661f8e0c6cc | www.lanacion.com.ar | 2026-05-14 | No | Revisar |
| 1c54ea5ea8653440 | www.lanacion.com.ar | 2026-05-16 | No | Revisar |
| 38c23c9e18e79ec2 | www.lanacion.com.ar | 2026-06-05 | No | Revisar |
| e5d97ae123be61b8 | www.lanacion.com.ar | 2026-06-22 | No | Revisar |
| 1b98338c03e2d828 | www.lanacion.com.ar | 2026-06-28 | No | Revisar |
| 5889cf3a24499d06 | www.lanacion.com.ar | 2026-07-08 | No | Revisar |
| 940738b28c0bba79 | www.lanacion.com.ar | 2026-07-10 | No | Revisar |
| b94a144c48a72474 | www.lanacion.com.ar | 2026-07-22 | No | Revisar |
| fa2c2a75f16d9ea9 | www.lanacion.com.ar | 2026-07-25 | No | Revisar |
| 9b124d9e8c543c18 | www.lanacion.com.ar | 2026-08-09 | No | Revisar |
| cab1e052ad293135 | www.lanacion.com.ar | 2026-08-14 | No | Revisar |
| bb6c5793e8600826 | www.lanacion.com.ar | 2026-09-06 | No | Revisar |
| e08f15a3d09bed54 | www.lanacion.com.ar | 2026-09-27 | No | Revisar |
| 6e8cec21474b4ad2 | www.lanacion.com.ar | 2026-10-22 | No | Revisar |
| 0c514458c891262d | www.lanacion.com.ar | 2026-11-02 | No | Revisar |
| 9a8e0ad780c3829a | www.lapoliticaonline.com | 2026-08-25 | No | Revisar |
| 004e55ffde6bd84a | www.lapoliticaonline.com | 2026-09-30 | No | Revisar |
| e65bf3152c0a7a03 | www.lapoliticaonline.com | 2026-10-20 | No | Revisar |
| e1bca26cf6aee6c4 | www.lavoz.com.ar | 2026-01-01 | No | Revisar |
| fef4a4c859ac25a8 | www.lavoz.com.ar | 2026-01-13 | No | Revisar |
| 8f4fd328bcd98ce0 | www.lavoz.com.ar | 2026-01-24 | No | Revisar |
| dc50a5741cdb300e | www.lavoz.com.ar | 2026-02-03 | No | Revisar |
| b901f29d799bad4e | www.lavoz.com.ar | 2026-02-14 | No | Revisar |
| cd34e0d96d5384df | www.lavoz.com.ar | 2026-03-22 | No | Revisar |
| 2904b3d1b8565b35 | www.lavoz.com.ar | 2026-04-19 | No | Revisar |
| c22997f42f952d1b | www.lavoz.com.ar | 2026-05-13 | No | Revisar |
| 7cdd5b4f2a84f14b | www.lavoz.com.ar | 2026-06-17 | No | Revisar |
| fd61e89b18178a91 | www.lavoz.com.ar | 2026-07-04 | No | Revisar |
| 3a2bb41e76fda854 | www.lavoz.com.ar | 2026-07-24 | No | Revisar |
| 70ec9c6b590fc34a | www.lavoz.com.ar | 2026-08-12 | No | Revisar |
| b6d71c6fd9aa5ff8 | www.lavoz.com.ar | 2026-08-23 | No | Revisar |
| 53d3d186b95d1e95 | www.lavoz.com.ar | 2026-09-14 | No | Revisar |
| 9b663641801345d9 | www.lavoz.com.ar | 2026-09-22 | No | Revisar |
| 28ed45b17162a2ca | www.lavoz.com.ar | 2026-10-28 | No | Revisar |
| c745a2e01519329a | www.lavoz.com.ar | 2026-11-08 | No | Revisar |
| 6f93720ab09dd100 | www.losandes.com.ar | 2026-07-12 | No | Revisar |
| 17e2538c7ccf90d2 | www.losandes.com.ar | 2026-08-06 | No | Revisar |
| b2402c9edddce443 | www.losandes.com.ar | 2026-09-06 | No | Revisar |
| c4ee4c69e9febf47 | www.losandes.com.ar | 2026-09-16 | No | Revisar |
| c88cd534b85148ed | www.losandes.com.ar | 2026-09-27 | No | Revisar |
| 65ded95390824107 | www.losandes.com.ar | 2026-10-01 | No | Revisar |
| 886469214f8a6fda | www.losandes.com.ar | 2026-11-02 | No | Revisar |
| 951f74b96d33ab43 | www.losandes.com.ar | 2026-11-08 | No | Revisar |
| 5e9f2b4341dd02ad | www.mdzol.com | 2026-07-24 | No | Revisar |
| 762930fc5d0895cf | www.mdzol.com | 2026-08-04 | No | Revisar |
| e2b0074cadbe51a0 | www.mdzol.com | 2026-08-13 | No | Revisar |
| 2d4a3cb7aa340bb3 | www.mdzol.com | 2026-09-02 | No | Revisar |
| 262a4d0f30d33432 | www.mdzol.com | 2026-10-24 | No | Revisar |
| 08c49f6d601ea104 | www.perfil.com | 2026-01-11 | No | Revisar |
| 3fe8f67e7dd55d07 | www.perfil.com | 2026-01-11 | No | Revisar |
| 59937e5947762e14 | www.perfil.com | 2026-01-14 | No | Revisar |
| 2379480e6d119b7b | www.perfil.com | 2026-02-01 | No | Revisar |
| a3ab9821a88f6380 | www.perfil.com | 2026-02-26 | No | Revisar |
| abda5dc5cc09d12e | www.perfil.com | 2026-02-28 | No | Revisar |
| 2567d040e6347618 | www.perfil.com | 2026-03-08 | No | Revisar |
| c14c2e6f8e8bf82c | www.perfil.com | 2026-03-10 | No | Revisar |
| 45d985144644decd | www.perfil.com | 2026-03-22 | No | Revisar |
| a9f48956dddf0cbb | www.perfil.com | 2026-03-29 | No | Revisar |
| e58c8d2fa6869ac2 | www.perfil.com | 2026-04-04 | No | Revisar |
| a7edb8a2b2df4d03 | www.perfil.com | 2026-04-05 | No | Revisar |
| 30cc93ac265c3869 | www.perfil.com | 2026-04-15 | No | Revisar |
| 0d2212c419bacdf4 | www.perfil.com | 2026-04-26 | No | Revisar |
| 756bee626252f1c0 | www.perfil.com | 2026-05-10 | No | Revisar |
| 8efb3b5c364936ba | www.perfil.com | 2026-05-24 | No | Revisar |
| 28761149885a34de | www.perfil.com | 2026-05-28 | No | Revisar |
| 13d26cc55f4aeef2 | www.perfil.com | 2026-06-03 | No | Revisar |
| a28c9e5293181e52 | www.perfil.com | 2026-06-07 | No | Revisar |
| ec90063dfe867300 | www.perfil.com | 2026-06-08 | No | Revisar |
| d61d11cd27e6f540 | www.perfil.com | 2026-06-11 | No | Revisar |
| 90d0d6113a117677 | www.perfil.com | 2026-06-16 | No | Revisar |
| a37312250fe09d27 | www.perfil.com | 2026-06-17 | No | Revisar |
| 23f3300c33de71fe | www.perfil.com | 2026-07-04 | No | Revisar |
| 8b45b5bd520d413a | www.perfil.com | 2026-07-12 | No | Revisar |
| 19fcdc2090548c3e | www.perfil.com | 2026-07-25 | No | Revisar |
| 8452ab8f2b7976a2 | www.perfil.com | 2026-07-29 | No | Revisar |
| 438b8d75ed87f265 | www.perfil.com | 2026-07-30 | No | Revisar |
| 2870769948fd9782 | www.perfil.com | 2026-08-01 | No | Revisar |
| 04946e86be0d4400 | www.perfil.com | 2026-08-09 | No | Revisar |
| 3db49df372996c2c | www.perfil.com | 2026-08-14 | No | Revisar |
| 0fcd5d18be2e9348 | www.perfil.com | 2026-08-16 | No | Revisar |
| f3f7af21e3197031 | www.perfil.com | 2026-08-28 | No | Revisar |
| 60e5be294ac380d8 | www.perfil.com | 2026-08-30 | No | Revisar |
| 6983674eee57a5e4 | www.perfil.com | 2026-09-09 | No | Revisar |
| 45f673de580ea9e2 | www.perfil.com | 2026-10-01 | No | Revisar |
| e9e498c34bfe5eb0 | www.perfil.com | 2026-10-16 | No | Revisar |
| 5e4604bc3d70617d | www.perfil.com | 2026-11-03 | No | Revisar |
| 20b779d04bd99065 | www.perfil.com | 2026-11-09 | No | Revisar |
| 28a28b77f2ac2d32 | www.rionegro.com.ar | 2026-07-25 | No | Revisar |
| e93e0c636e8c7582 | www.rionegro.com.ar | 2026-08-25 | No | Revisar |
| 89e3b8f205aab90c | www.rionegro.com.ar | 2026-09-05 | No | Revisar |
| 53ab71f84d9fcadc | www.rionegro.com.ar | 2026-10-13 | No | Revisar |
| e9e18a2590c7566a | www.rionegro.com.ar | 2026-11-07 | No | Revisar |
| d8b19106d3b687bc | www.tiemposur.com.ar | 2026-07-19 | No | Revisar |
| 358037b0e61b08dc | www.tiemposur.com.ar | 2026-09-08 | No | Revisar |
| b2c5b099d77da648 | www.todojujuy.com | 2026-07-26 | No | Revisar |
| 92d2dbaa68fd3ac2 | www.todojujuy.com | 2026-08-26 | No | Revisar |

## Criterio de uso

- `coherencia_documento` es la proporción de acuerdo en las variables principales definidas por el esquema detectado. El umbral configurado es 0.75 (75.0%).
- Los análisis consensuales deben usar únicamente documentos con `usar_analisis_consensual == TRUE`.
- Para análisis específicos puede usarse el acuerdo de la variable correspondiente, sin exigir acuerdo total del documento.
- Las referencias que no son personas no reciben un rol.
- No se infiere que una persona sea socióloga si el texto no lo permite.
- La fecha de corte 2026 todavía no está confirmada metodológicamente.
Se registraron 3 documentos truncados; deben interpretarse con cautela.

## Archivos de trabajo

- `exportaciones/2026/muestra_llm.csv`: documentos válidos seleccionados.
- `exportaciones/2026/anotaciones_llm.csv`: respuestas individuales de ambos modelos.
- `exportaciones/2026/coherencia_llm.csv`: acuerdos y elegibilidad analítica.

## Próximo paso

Congelar el prompt y aplicar la codificación automática al corpus. Informar siempre la cobertura del subconjunto consensual y, cuando sea relevante, comparar con el total de documentos válidos.
