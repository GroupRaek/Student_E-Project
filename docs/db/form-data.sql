-- The fixed choices printed on form QF-AD-100-04 (issued 4 Nov 2568).
-- Run this ONCE, after schema.sql. Running it again gives an error, and adds nothing twice.
-- The Thai text is copied from the form. If the form changes, ask staff before changing it here.
-- No price limits here: their start dates are not confirmed yet. See er-diagram.md.

SET NAMES utf8mb4;  -- this file contains Thai text

-- Section 4: strategies of Chiang Mai University
INSERT INTO strategies (level, number, name, is_other) VALUES
    ('cmu', 1, 'ส่งเสริมการพัฒนาที่ยั่งยืนด้านพลังงาน สิ่งแวดล้อม และนวัตกรรมฐานชีวภาพ (Biopolis Platform)', FALSE),
    ('cmu', 2, 'ส่งเสริมการพัฒนาที่ยั่งยืนด้านนวัตกรรมการแพทย์สุขภาพ และการดูแลผู้สูงอายุ (Medicopolis Platform)', FALSE),
    ('cmu', 3, 'ส่งเสริมการพัฒนาที่ยั่งยืนด้านล้านนาสร้างสรรค์ (Creative Lanna Platform)', FALSE),
    ('cmu', 4, 'ส่งเสริมการพัฒนาที่ยั่งยืนด้านการจัดการศึกษาเพื่อรองรับทักษะแห่งอนาคต (Education Platform)', FALSE),
    ('cmu', 5, 'ส่งเสริมการใช้ประโยชน์จากงานวิจัย นวัตกรรม และการเชื่อมโยงสู่ความร่วมมือระดับโลก (Research and Innovation platform + PM 2.5 Related NCDs)', FALSE),
    ('cmu', NULL, 'อื่นๆ', TRUE);  -- the student must write which one

-- Section 5: strategies of the Faculty of Engineering
INSERT INTO strategies (level, number, name) VALUES
    ('faculty', 1, 'ใส่ใจ หลักสูตร (มาตรฐานสากล) สร้าง Education Platform ที่สนับสนุนการดำเนินการด้านการพัฒนาหลักสูตร เพื่อผลิตวิศวกรตามมาตรฐานสากล'),
    ('faculty', 2, 'ใส่ใจ นักศึกษา (วิชาการดี ทักษะเด่น บุคลิกเยี่ยม) พัฒนานักศึกษาเพื่อยกระดับทักษะต่างๆ Transferable Skills ทั้ง 6 ด้าน + English Skill + Social Skill รวมถึงสร้างระบบการดูแลด้านอารมณ์'),
    ('faculty', 3, 'ใส่ใจ งานวิจัย (ชั้นนำ มิตรสิ่งแวดล้อม) ส่งเสริม สนับสนุน ผลักดัน งานวิจัยชั้นนำ และนวัตกรรม ที่มีคุณภาพระดับสากล เป็นมิตรต่อสิ่งแวดล้อม และตอบสนองต่อการพัฒนาประเทศที่ยั่งยืน'),
    ('faculty', 4, 'ใส่ใจ องค์กร (โปร่งใส มีส่วนร่วม) การจัดการองค์กรที่ทันสมัย คล่องตัว สร้างความมีส่วนร่วมจากทุกภาคส่วน มีธรรมาภิบาล และเป็นองค์กรที่เป็นมิตรต่อสิ่งแวดล้อม');

-- Section 10: types of spending
INSERT INTO budget_categories (name, is_other) VALUES
    ('ค่าตอบแทน', FALSE),
    ('ค่าใช้สอย', FALSE),
    ('ค่าวัสดุ', FALSE),
    ('ค่าครุภัณฑ์', FALSE),
    ('ทุนการศึกษา/ทุนนักวิจัย', FALSE),
    ('อื่นๆ', TRUE);  -- at most 10% of the budget
