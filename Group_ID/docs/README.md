# Báo cáo

Đã tạo `Report.pdf` cùng bản nguồn [`Report.md`](Report.md). PDF hiện có 12 trang tổng cộng; 11 trang nội dung trước phần tài liệu tham khảo, theo bố cục hai cột kiểu IEEE. Báo cáo có công thức và giải thích biến, năm hình có chú thích và được dẫn trong văn bản, bảng số liệu, phân tích độ phức tạp, kết quả hai ứng dụng và ba công trình nghiên cứu liên quan ngoài bài gốc. Đây là bản thảo: tên nhóm/thành viên để trống theo yêu cầu; nhóm xác nhận đã đọc ba công trình liên quan và hướng hemoglobin/bộ dữ liệu đã được giảng viên xác nhận. Nhóm vẫn cần hiệu đính cách diễn giải trước khi nộp.

Tạo lại PDF trên Windows (cần Pandoc và Microsoft Edge):

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File docs\build_report.ps1
```

## Nội dung báo cáo

1. Giới thiệu bài toán khai thác tập phổ biến (Frequent Itemset Mining, FIM), mục tiêu và đóng góp của bản cài đặt Eclat.
2. Nền tảng: bài Zaki (2000), danh sách TID dọc (TID-list), lớp tương đương tiền tố (prefix equivalence class), tìm kiếm từ dưới lên (bottom-up search); trình bày giả mã và giải thích ngưỡng support.
3. Thiết kế/cài đặt: danh sách TID dạng vector làm bản chuẩn (baseline), phép giao hai danh sách, biến thể vector bit (BitVector), giao diện dòng lệnh (CLI), vào/ra (I/O), độ phức tạp và kiểm thử.
4. Thực nghiệm: cấu hình máy, nguồn gốc dữ liệu (provenance), độ đúng 20/20 so với SPMF, thời gian chạy, bộ nhớ, số itemset đầu ra, khả năng mở rộng (scalability) và thử nghiệm độ rộng giao dịch. Dùng CSV trong `../results/` làm nguồn số liệu cho bảng/biểu đồ.
5. Ứng dụng: luật kết hợp (association rules) trên UCI Online Retail, 10 luật có lift cao nhất; k-mer protein hemoglobin alpha/beta từ snapshot UniProt, kèm tỷ lệ support và giới hạn cỡ mẫu.
6. Thảo luận đánh đổi (trade-off), ít nhất hai hướng tối ưu tiếp theo và kết luận.

Tài liệu tham khảo hiện có bài gốc Zaki (2000), Han–Pei–Yin (2004), Zaki–Hsiao (2002), Borgelt (2012), cùng nguồn dữ liệu. Nhóm xác nhận đã đọc ba công trình liên quan được trích dẫn. SPMF/JVM chỉ dùng làm bản cài đặt tham chiếu; nhóm không sử dụng mã nguồn SPMF.

Notebook đã có phần chạy ứng dụng protein và tạo lại biểu đồ; URL repository công khai đã được điền vào cấu hình và README có liên kết mở notebook từ nhánh `main` trên Colab. Tuy nhiên, bản công khai hiện chưa phản ánh một số cập nhật tài liệu gần đây. Cần đồng bộ phiên bản hiện tại rồi chạy notebook từ kernel mới trên Colab trước khi nộp.
