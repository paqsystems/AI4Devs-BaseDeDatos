# Registro de Prompts

Este archivo contiene todos los prompts enviados durante las sesiones de trabajo.

---

## Prompt #1
**Fecha:** 2025-11-30  
**Hora:** 19:16:49  
**Prompt:**
```
a partir de ahora, TODOS los prompts que escriba te pido los grabes en el archivo "prompts.md" que se encuenta en la carpeta "PROMPTS". separa adecuadamente cada uno de ellos con un título identificatorio (número de prompt, fecha, hora)
```

---

## Prompt #2
**Fecha:** 2025-11-30  
**Hora:** 19:17:09  
**Prompt:**
```
Te pido que, como un experto Architecto de Sistemas y DBA con dominio en el diseño de sistemas usando DDD,

compares el diseño de la base de datos actual donde estamos conectados en Postgre, lo compares con el nuevo diseño que figura en el archivo ERD.md en formato mermaid,

y planifiques :

1) todos los cambios que se deben realizar en la base de datos para cumplir con el nuevo diseño.

2) que cumplan con todas las reglas de normalización de bases de datos

3) Proponer nuevos indices y relaciones de integridad referencial que optimicen las consultas y accesos que estimas básicos realizar con las nuevas tablas
```

---

## Prompt #3
**Fecha:** 2025-11-30  
**Hora:** 19:44:43  
**Prompt:**
```
Revisado el archivo PROMPTS/PlanMigracionBD.md para analizar todos los cambios propuestos, paso a responder las inquietudes y definir los proximos pasos

1) mantener las tablas Education/WorkExperience/Resume 

2) Hacer backup de la base de datos actual

3) Ejecutar PROMPTS/migracion-completa.sql en ambiente de desarrollo

4) Actualizar backend/prisma/schema.prisma con el nuevo schema

5) Ejecutar npx prisma migrate dev para sincronizar Prisma

6) Validar todas las relaciones y constraints

7) mover los archivos PlanMigracionBD.md y migracion-completa.sql de la carpeta PROMPTS a la carpeta BACKEND/Prisma
```

---

## Prompt #4
**Fecha:** 2025-11-30  
**Hora:** 19:50:27  
**Prompt:**
```
ya revisé todos los pasos propuestos, procede ejecutar estos pasos, pero uno por uno, no comiences un nuevo paso sin antes haberte aprobado el anterior
```

---

## Prompt #5
**Fecha:** 2025-11-30  
**Hora:** 19:54:07  
**Prompt:**
```
no está activo Docker. procedí a hacer el backup con PGAdmin. continúa con el próximo paso
```

---

## Prompt #6
**Fecha:** 2025-11-30  
**Hora:** 19:56:37  
**Prompt:**
```
vamos a instalar docker-engine así procesas vos todos los pasos.
```

---

## Prompt #7
**Fecha:** 2025-11-30  
**Hora:** 19:58:37  
**Prompt:**
```
docker-desktop no se puede ejecutar porque no es compatible con la versión de Windows Server. por favor, instalar la otra modalidad compatbile con este servidor
```

---

## Prompt #8
**Fecha:** 2025-11-30  
**Hora:** 20:42:33  
**Prompt:**
```
no consigo instalar el docker en ninguna de sus formas, así que volveremos a que me pases todos los pasos a ejecutar
```

---

## Prompt #9
**Fecha:** 2025-11-30  
**Hora:** 21:01:52  
**Prompt:**
```
ya ejecuté el archivo backend/prisma/migracion-completa-ejecutar.sql. satisfactoriamente. indicame el otro paso a realizar
```

---

## Prompt #10
**Fecha:** 2025-11-30  
**Hora:** 21:17:12  
**Prompt:**
```
está todo bien. a paritr del proximo prompt, graba todos los prompts que te escriba en el archivo @PROMPTS/Prompts.md
```

---

## Prompt #11
**Fecha:** 2025-11-30  
**Hora:** 21:18:42  
**Prompt:**
```
te pido para ir finalizando, que me generes en el git una nueva rama DB-PAQ y hagas un commit+push
```

---

