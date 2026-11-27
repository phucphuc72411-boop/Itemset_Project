# Báo cáo

`Report.pdf` chưa được tạo; phần PDF, xác nhận cuối với giảng viên, chạy sạch notebook Colab và nộp repository vẫn cần nhóm hoàn tất. Báo cáo phải tuân thủ IEEE conference format, dài 10-15 trang (không tính tài liệu tham khảo/phụ lục), viết bằng tiếng Việt, có bài báo gốc của thuật toán và ít nhất 3 tài liệu liên quan.

## Dàn ý làm việc

1. Giới thiệu bài toán FIM, mục tiêu và đóng góp của bản Eclat.
2. Nền tảng: bài Zaki (2000), vertical tid-lists, prefix equivalence classes, bottom-up search; tự viết giả mã và giải thích support threshold.
3. Thiết kế/cài đặt: vector TID baseline, giao hai danh sách, BitVector variant, CLI/I/O, độ phức tạp và kiểm thử.
4. Thực nghiệm: cấu hình máy, dataset provenance, correctness 20/20 so SPMF, runtime/memory/output count, scalability và transaction-width experiments. Dùng CSV trong `../results/` làm nguồn bảng/biểu đồ.
5. Ứng dụng: association rules trên UCI Online Retail, top-10 lift; protein k-mer hemoglobin alpha/beta từ snapshot UniProt, kèm support ratio và giới hạn cỡ mẫu.
6. Thảo luận trade-offs, ít nhất hai hướng tối ưu tiếp theo và kết luận.

Trong phần references, dẫn bài gốc Zaki và ít nhất ba tài liệu liên quan được nhóm thực sự đọc. Nêu rõ SPMF/JVM dùng làm implementation tham chiếu và không dùng source code của nó.

Không tạo PDF rỗng hoặc placeholder mang tên `Report.pdf`; chỉ thêm file này khi đã là bản báo cáo thực sự.
