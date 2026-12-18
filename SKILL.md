---
name: tax-cit-03tndn-finalization
description: >-
  Kích hoạt khi: Cuối năm tài chính (hạn chậm nhất ngày cuối tháng thứ 3 kể từ ngày kết thúc năm tài chính) cần lập Quyết toán Thuế TNDN Mẫu 03/TNDN. Hướng dẫn lập hoàn chỉnh Tờ khai quyết toán Thuế TNDN Mẫu 03/TNDN và các phụ lục đi kèm theo Luật Thuế TNDN số 67/2025/QH15, xác định đúng bậc thuế suất 15%, 17% hay 20% theo ngưỡng doanh thu. Đầu ra: Tờ khai quyết toán 03/TNDN và đầy đủ các phụ lục (03-1A, 03-2, 03-3A, GDLK nếu có).
---

# Lập Quyết toán Thuế TNDN 03/TNDN (thuế suất 15/17/20% Luật 67/2025)

> **Nhóm chuyên môn:** Thuế & Kế toán Doanh nghiệp 2026 | **Repository:** `vbc-official/tax-cit-03tndn-finalization`

## 1. Khi nào kích hoạt
- Cuối năm tài chính (hạn chậm nhất ngày cuối tháng thứ 3 kể từ ngày kết thúc năm tài chính) cần lập Quyết toán Thuế TNDN Mẫu 03/TNDN.
- Doanh nghiệp có tổng doanh thu năm thuộc diện áp dụng thuế suất ưu đãi 15% (<= 3 tỷ) hoặc 17% (> 3 tỷ đến <= 50 tỷ) theo Luật Thuế TNDN 67/2025/QH15.
- Cần đối chiếu đồng bộ giữa Báo cáo KQKD trên BCTC (chỉ tiêu A1) và Thu nhập tính thuế trên 03/TNDN.

## 2. Căn cứ pháp lý & Chuẩn nghiệp vụ
- Luật Thuế TNDN số 67/2025/QH15 (có hiệu lực từ 01/10/2025, áp dụng cho kỳ tính thuế TNDN từ năm 2025/2026) quy định 3 mức thuế suất: 15%, 17% và 20%.
- Nghị định 320/2025/NĐ-CP quy định chi tiết thi hành Luật Thuế TNDN số 67/2025/QH15.
- Mẫu biểu Tờ khai 03/TNDN và các phụ lục 03-1A/TNDN, 03-2/TNDN, 03-3A/TNDN, GDLK.

## Quy chuẩn Kỹ thuật Trình bày Văn bản & Hợp đồng Chuẩn Nhà nước (Nghị định 30/2020/NĐ-CP)

Khi soạn thảo hoặc xuất bản in văn bản hành chính, hợp đồng, hồ sơ thủ tục hành chính, bắt buộc tuân thủ **Phụ lục I Nghị định 30/2020/NĐ-CP**:

| Thành phần kỹ thuật | Quy chuẩn bắt buộc |
| :--- | :--- |
| **Khổ giấy** | Khổ **A4 (210 mm x 297 mm)**, mặc định trình bày theo chiều dài (portrait); chỉ xoay ngang (landscape) khi có bảng, biểu rộng không làm phụ lục riêng. |
| **Định lề trang** | Lề trên: **20-25 mm** - Lề dưới: **20-25 mm** - Lề trái: **30-35 mm** - Lề phải: **15-20 mm**. |
| **Phông chữ & Bảng mã** | Phông **Times New Roman**, bảng mã **Unicode (TCVN 6909:2001)**, chữ **màu đen**. |
| **Cỡ chữ nội dung chính** | Cỡ **13 hoặc 14** (kiểu chữ đứng); lùi đầu dòng đoạn 1 cm hoặc 1,27 cm; khoảng cách đoạn tối thiểu 6 pt; giãn dòng đơn đến 1,5 lines. |
| **Đánh số trang** | Đánh bằng **chữ số Ả Rập** (cỡ 13-14, kiểu chữ đứng), **canh giữa lề trên** và **ẩn số trang 1**. |
| **Thể thức đầu trang** | Quốc hiệu (12-13 pt in hoa đậm) & Tiêu ngữ (13-14 pt đậm, gạch chân liền); Tên cơ quan (12-13 pt in hoa đậm, gạch dưới dài 1/3-1/2); Số/ký hiệu (13 pt đứng); Địa danh, ngày tháng năm (13-14 pt nghiêng, ngày < 10 và tháng 1, 2 thêm số 0). |

Mẫu HTML/CSS in A4 chuẩn đã được đính kèm sẵn tại `templates/mau-van-ban-a4-nd30.html`.


## 3. Dữ liệu đầu vào cần thu thập
| Thông tin cần có | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **BCTC năm đã hoàn thiện** | Bảng Cân đối kế toán, Báo cáo Kết quả hoạt động kinh doanh (Lợi nhuận kế toán trước thuế -> Chỉ tiêu A1). |
| **Tổng doanh thu năm xác định thuế suất** | Tổng doanh thu của năm trước liền kề (hoặc năm hiện hành theo quy định Luật 67/2025) để xét ngưỡng 3 tỷ và 50 tỷ. |
| **Bảng kê điều chỉnh B2 - B11** | Chi phí không được trừ B4, chênh lệch tỷ giá đánh giá lại, doanh thu tính thuế khác. |
| **Thông tin ưu đãi & chuyển lỗ** | Hồ sơ miễn giảm theo NQ 198/2025 (nếu có), bảng theo dõi lỗ 5 năm và chứng từ đã tạm nộp. |

## 4. Quy trình thực hiện từng bước
### Bước 1: Xác định thuế suất TNDN áp dụng theo Luật 67/2025/QH15
  - Kiểm tra điều kiện doanh thu và mối quan hệ liên kết (lưu ý DN có quan hệ liên kết với DN lớn không thuộc diện áp dụng 15%/17% theo quy định chống chia tách).
  - Xác định mức thuế suất: 15% (doanh thu năm <= 3 tỷ đồng), 17% (doanh thu năm > 3 tỷ đến <= 50 tỷ đồng), hoặc 20% (trường hợp còn lại).

### Bước 2: Lập Phụ lục 03-1A/TNDN và kết chuyển Chỉ tiêu A1
  - Nhập số liệu doanh thu, giá vốn, chi phí tài chính, bán hàng, quản lý từ Báo cáo KQKD vào Phụ lục 03-1A/TNDN.
  - Đảm bảo Tổng lợi nhuận kế toán trước thuế trên 03-1A/TNDN khớp tuyệt đối với Chỉ tiêu A1 trên Tờ khai 03/TNDN.

### Bước 3: Thực hiện điều chỉnh từ Lợi nhuận kế toán sang Thu nhập chịu thuế (B1 - B14)
  - Điền đầy đủ các khoản điều chỉnh tăng (B2 - B7, trọng tâm B4 chi phí không được trừ) và điều chỉnh giảm (B9 - B11, như hoàn nhập dự phòng đã loại năm trước, lãi chênh lệch tỷ giá chưa thực hiện của tiền/phải thu).
  - Kiểm tra Thu nhập chịu thuế B12 = A1 + B1 - B8; tách riêng thu nhập từ chuyển nhượng BĐS nếu có.

### Bước 4: Kết chuyển lỗ, tính thuế và áp dụng ưu đãi miễn giảm
  - Lập Phụ lục 03-2/TNDN để chuyển lỗ các năm trước vào Chỉ tiêu C3a (tối đa không quá thu nhập dương C2).
  - Tính thuế TNDN phát sinh theo thuế suất 15%/17%/20%, trừ số thuế được miễn giảm (ví dụ miễn 3 năm theo NQ 198/2025 trên Phụ lục 03-3A) để ra Chỉ tiêu D1.

### Bước 5: Đối chiếu số đã tạm nộp và hoàn thiện hồ sơ quyết toán
  - Điền số thuế TNDN đã tạm nộp trong năm (và nộp thừa năm trước chuyển sang) vào Chỉ tiêu E1 để xác định số còn phải nộp (G1) hoặc nộp thừa.
  - Kiểm tra ngưỡng 80% tạm nộp và xuất bộ tờ khai XML nộp kèm BCTC qua eTax.

## 5. Công thức & Quy tắc kiểm soát
- Thu nhập chịu thuế (B12) = Lợi nhuận kế toán trước thuế (A1) + Điều chỉnh tăng (B1) - Điều chỉnh giảm (B8).
- Thu nhập tính thuế (C4) = Thu nhập chịu thuế (C1) - Thu nhập miễn thuế (C2) - Lỗ kết chuyển (C3).
- Thuế suất TNDN (Luật 67/2025): 15% (DT <= 3 tỷ); 17% (3 tỷ < DT <= 50 tỷ); 20% (DT > 50 tỷ hoặc có quan hệ liên kết không đủ điều kiện).

## 6. Lỗi thường gặp & Checklist nghiệm thu
### Lỗi thực tế cần tránh
- [!] Tự động áp dụng thuế suất 15% hoặc 17% dù doanh nghiệp có quan hệ liên kết với doanh nghiệp không đáp ứng điều kiện doanh thu theo Luật 67/2025/QH15.
- [!] Quên loại trừ chênh lệch tỷ giá đánh giá lại cuối năm của khoản mục tiền và nợ phải thu tại chỉ tiêu điều chỉnh giảm hoặc điều chỉnh tăng.
- [!] Không đối chiếu khớp giữa chỉ tiêu E1 (thuế đã tạm nộp) trên 03/TNDN với số thực nộp trên sổ cái TK 3334 và cổng eTax.

### Checklist đầu ra bắt buộc
- [ ] Tờ khai quyết toán 03/TNDN và đầy đủ các phụ lục (03-1A, 03-2, 03-3A, GDLK nếu có).
- [ ] Bảng thuyết minh căn cứ xác định thuế suất 15%, 17% hay 20%.
- [ ] Bảng giải trình chi tiết các khoản điều chỉnh tăng/giảm từ A1 sang B12.
- [ ] Bút toán hạch toán thuế TNDN hiện hành bổ sung (TK 8211 / TK 3334) sau quyết toán.
