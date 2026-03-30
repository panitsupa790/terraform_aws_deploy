# 🚀 AWS Zero-Cost Serverless Deployment Guide

คู่มือสรุปวิธี Deploy โปรเจกต์ Next.js บน AWS โดยใช้สถาปัตยกรรม **Lambda + Lambda Web Adapter** เพื่อให้ระบบสามารถ **Scale-to-Zero** (ปิดตัวเองเมื่อไม่มีคนใช้) ทำให้มีค่าใช้จ่ายเป็น **$0** เสมอในแต่ละเดือน

## 📋 สิ่งที่ต้องเตรียม (Prerequisites)

1.  **AWS Account**: สมัครและ Login ให้เรียบร้อย
2.  **AWS CLI v2**: ติดตั้งลงเครื่องและรัน `aws configure` (ใช้ Region `ap-southeast-1`)
3.  **Docker Desktop**: เปิดทิ้งไว้ขณะทำการ Build/Push
4.  **Terraform**: ติดตั้งลงเครื่องเพื่อให้สั่งรันไฟล์ `.tf` ได้

**Create User ใน IAM AWS หลังจาก กดเข้าที่ ชื่อ user เเล้วไปที่หัวข้อ Security credentials เเล้ว ไปสร้าง Access Keys**

## หลังจากได้ access key มาให้เปิด cli เเล้วใช้คำสั่ง ##
"aws configure"
## เเล้วให้กรอก access key ลงไป ส่วนของ server ให้กรอก ap-southeast-1
## output ให้กรอกเป็น json

---

## ⚡ ขั้นตอนการ Deploy (Step-by-Step)

### 1. ตั้งค่าตัวแปร (Variables)
เข้าไปที่ไฟล์ `terraform.tfvars` แล้วใส่ค่าจริงให้ครบ:
*   `database_url`: ใช้ Session Pooler URL จาก Supabase (พอร์ต 5432)
*   `nextauth_secret`: สุ่มตัวอักษรอะไรก็ได้ยาวๆ เพื่อความปลอดภัย

### 2. จองพื้นที่เก็บข้อมูลบน AWS (ECR)
เปิด Terminal ในโฟลเดอร์ `terraform-aws` แล้วรัน:
```bash
terraform init
terraform apply -target="aws_ecr_repository.app_repo"
```
*(พิมพ์ `yes` เพื่อยืนยัน)*

### 3. ล็อกอิน และ Push รูปภาพแอปขึ้นไป
ถอยออกมาที่โฟลเดอร์หลักของโปรเจกต์เว็บ (โฟลเดอร์ที่มี `Dockerfile`) แล้วรัน 3 คำสั่งนี้:

**A. ล็อกอินเข้า AWS Docker Registry:**
```bash
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin 921274142502.dkr.ecr.ap-southeast-1.amazonaws.com
```

**B. Build แอป (สำคัญ: ต้องใส่ `--provenance=false` เพื่อให้ AWS ยอมรับ):**
```bash
docker build --platform linux/amd64 --provenance=false -t wellness-app .
```

**C. ติดป้ายและดันขึ้นฟ้า:**
```bash
docker tag wellness-app:latest 921274142502.dkr.ecr.ap-southeast-1.amazonaws.com/wellness-app:latest
docker push 921274142502.dkr.ecr.ap-southeast-1.amazonaws.com/wellness-app:latest
```

### 4. สั่งสร้างระบบทั้งหมด (Final Apply)
กลับมาที่โฟลเดอร์ `terraform-aws` แล้วรัน:
```bash
terraform apply
```
*(พิมพ์ `yes` เพื่อยืนยัน)*

---

## 🛠️ การแก้ไขปัญหาเบื้องต้น (Troubleshooting)

*   **Error 403 Forbidden**: หากเปิด URL แล้วเจอหน้านี้ ให้รอประมาณ 1 นาทีเพื่อให้สิทธิ์ IAM กระจายตัว หรือกด `Ctrl + F5` เพื่อล้าง Cache เบราว์เซอร์
*   **MongoDB Error**: หาก Build ไม่ผ่านเพราะหา MongoDB ไม่เจอ ให้เช็คไฟล์ `src/lib/mongodb.ts` ว่ามีการเช็คเงื่อนไข `if (!uri)` เพื่อข้ามการ Error ตอน Build หรือยัง
*   **Suspense Error**: หากเจอ Error เกี่ยวกับ `useSearchParams()`, ให้เพิ่ม `missingSuspenseWithCSRBailout: false` ในไฟล์ `next.config.mjs`

---

## 🏁 ตรวจสอบผลลัพธ์
เมื่อรันเสร็จ Terraform จะคายลิงก์ที่ชื่อว่า `lambda_function_url` มาให้ ให้ใช้ลิงก์นั้นเข้าใช้งานได้ทันที!

## วิธีใช้งานหน้าเว็ป

1. เข้าไปที่หน้าเว็ป
2. เลือกบัญชี student เเล้วเลือก stu_nu_0001
    