# Game_Movement
# 2D Zombie Survival Game (Godot 4)

เกม 2D แนว **Stardew Valley ผสม Zombie Survival**  
พัฒนาด้วย **Godot 4**  
โฟกัสระบบศัตรู (Zombie), การต่อสู้, ไอเทมดรอป และ AI เบื้องต้น

---

## Features Overview

### Player System
- เดินได้ 4 ทิศ (ขึ้น / ลง / ซ้าย / ขวา)
- ระบบโจมตี (Attack)
  - ใช้ `AnimatedSprite2D`
  - มี `AttackHitbox (Area2D)`
  - ปรับตำแหน่ง hitbox ตามทิศที่หัน
- ระบบ HP
- Player สามารถ:
  - โจมตี Zombie
  - รับดาเมจจาก Zombie
  - ตายได้ (หยุดการควบคุม)

---

### Zombie (Monster) System
- Zombie เป็น `CharacterBody2D`
- มีระบบ:
  - HP
  - Knockback เมื่อโดนโจมตี
  - Attack range
  - Attack cooldown
  - Detection radius
- Zombie สามารถ:
  - ไล่ Player เมื่อเข้าใกล้
  - โจมตี Player
  - เดินสุ่มเมื่อไม่เห็น Player

---

### Zombie AI
- ใช้ระบบ AI พื้นฐาน:
  - ไล่ Player เมื่ออยู่ในระยะ
  - เดินสุ่มเมื่อไม่พบ Player
- ปรับปรุงปัญหา:
  - แก้ Zombie หยุดนิ่งหลังโดนตี
  - แก้ Zombie ค้างเมื่อชนกำแพง
- ใช้:
  - `current_direction`
  - `RayCast2D` สำหรับหลบสิ่งกีดขวาง

---

### Combat System
- Zombie โจมตี Player เมื่อ:
  - อยู่ใน `attack_range`
  - หมด `attack_cooldown`
- มี animation แยกตามทิศ
- Lock การเคลื่อนที่ระหว่างโจมตี (`is_attacking`)
- ใช้ signal:
  ```gdscript
  animation_finished
