# Kết quả thực nghiệm

Môi trường đo hiện tại: MSI Pulse GL66 11UDK, Intel Core i7-11800H (16 luồng logic), RAM 15,71 GiB, Julia 1.12.6 qua Juliaup. Kiểm tra nhanh riêng cho Colab dùng Julia 1.11.4. Đối chiếu SPMF dùng bản phát hành v2.69 / Eclat v2.65 với Eclipse Temurin JRE 25.0.5.1. Tệp benchmark và mã băm được ghi trong `data/benchmark/README.md`.

Các tệp CSV trong thư mục này được tạo bởi `benchmarks/run_all_benchmarks.jl` và nên được giữ cùng báo cáo để tái tạo biểu đồ và thống kê tóm tắt. Mỗi dòng ghi một bộ dữ liệu/ngưỡng `minsup`/cách biểu diễn/lần lặp, thời gian thuật toán, tổng số byte cấp phát, RSS đỉnh của tiến trình và số itemset đầu ra.

Sau khi chạy xong, tạo bảng trung vị bằng `julia --project=. benchmarks/summarize_results.jl results/retail_variants.csv results/retail_summary.csv` (lặp lại cho từng bộ dữ liệu).

Đây là phép đo nội bộ giữa vector TID và vector bit (BitVector). Phép so sánh tính đúng đắn với SPMF được chạy riêng bằng `benchmarks/compare_spmf.jl`; đưa số itemset khớp/không khớp vào báo cáo. Dữ liệu thô vẫn nằm ngoài Git trong `data/benchmark/`.

Quan sát ban đầu từ các dãy đo: số itemset đầu ra tăng khi `minsup` giảm (Retail 45→135, Chess 622→8.227, Accidents 31→529, T10I4D100K 10→60). BitVector nhanh hơn đáng kể trên Chess và Accidents dày; vector TID thường nhanh và nhẹ hơn trên Retail và T10I4D100K thưa. Đây là kết quả phụ thuộc từng bộ dữ liệu, không phải khẳng định rằng bitset luôn tốt hơn.
