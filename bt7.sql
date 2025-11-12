-- Index cho email (tìm kiếm nhanh)
CREATE UNIQUE INDEX idx_sinhvien_email ON SinhVien (email);

-- Index cho khóa ngoại lop_id (JOIN nhanh)
CREATE INDEX idx_sinhvien_lop_id ON SinhVien (lop_id);

-- Index cho que_quan (báo cáo theo địa phương)
CREATE INDEX idx_sinhvien_que_quan ON SinhVien (que_quan);

-- Index composite cho (gioi_tinh, que_quan) (báo cáo kết hợp)
CREATE INDEX idx_sinhvien_gioi_tinh_que_quan ON SinhVien (gioi_tinh, que_quan);

-- Index cho khóa ngoại trên bảng BangDiem (RẤT QUAN TRỌNG VÌ BẢNG LỚN)
CREATE INDEX idx_bangdiem_sinh_vien_id ON BangDiem (sinh_vien_id);
CREATE INDEX idx_bangdiem_mon_hoc_id ON BangDiem (mon_hoc_id);

-- 2.1. Tạo View phức tạp: Thông tin SV + Lớp + Điểm TB
CREATE VIEW v_bao_cao_diem AS
SELECT
    sv.ma_sv,
    sv.ho_ten,
    sv.email,
    lh.ten_lop,
    COUNT(bd.id) AS so_mon_hoc,
    AVG(bd.diem_so) AS diem_trung_binh
FROM
    SinhVien sv
JOIN
    LopHoc lh ON sv.lop_id = lh.id
JOIN
    BangDiem bd ON sv.id = bd.sinh_vien_id
GROUP BY
    sv.id, sv.ma_sv, sv.ho_ten, sv.email, lh.ten_lop;

-- 2.2. Tạo View cho thống kê kếp lớp
CREATE VIEW v_thong_ke_lop AS
SELECT
    ten_lop,
    COUNT(ma_sv) AS si_so,
    AVG(diem_trung_binh) AS diem_tb_lop,
    -- Phân loại học lực
    CASE
        WHEN AVG(diem_trung_binh) >= 8.0 THEN 'Giỏi'
        WHEN AVG(diem_trung_binh) >= 6.5 THEN 'Khá'
        WHEN AVG(diem_trung_binh) >= 5.0 THEN 'Trung Bình'
        ELSE 'Yếu'
    END AS hoc_luc_lop
FROM
    v_bao_cao_diem
GROUP BY
    ten_lop;

-- 2.3. Tạo Materialized View cho báo cáo tổng hợp toàn trường
CREATE MATERIALIZED VIEW mv_thong_ke_toan_truong AS
SELECT
    sv.que_quan,
    sv.gioi_tinh,
    COUNT(vbd.ma_sv) AS so_luong,
    AVG(vbd.diem_trung_binh) AS diem_tb_tinh
FROM
    v_bao_cao_diem vbd
JOIN
    SinhVien sv ON vbd.ma_sv = sv.ma_sv -- JOIN để lấy các cột không có trong View
GROUP BY
    sv.que_quan, sv.gioi_tinh;

-- Lệnh làm mới MV
-- REFRESH MATERIALIZED VIEW mv_thong_ke_toan_truong;


-- View cho sinh viên
CREATE VIEW v_sinh_vien_ca_nhan AS
SELECT
    ma_sv,
    ho_ten,
    email,
    ten_lop,
    diem_trung_binh
FROM
    v_bao_cao_diem
WHERE
    email = CURRENT_USER;

-- View cho giảng viên
CREATE VIEW v_giang_vien AS
SELECT
    ma_sv,
    ho_ten,
    ten_lop,
    diem_trung_binh
FROM
    v_bao_cao_diem;

