# Phân tích kết quả đo

## Độ đúng

Tệp `spmf_correctness.csv` ghi đủ ma trận 4 bộ dữ liệu × 5 ngưỡng. Cả 20 cấu hình đều khớp chính xác itemset và support (không có sai khác). Trước khi so sánh, thứ tự item trong từng itemset được chuẩn hóa vì SPMF có thể in theo thứ tự nội bộ khác.

## Số lượng đầu ra và đánh đổi cách biểu diễn

Khi `minsup` tuyệt đối giảm, số itemset phổ biến tăng trong cả bốn dãy benchmark: Retail từ 45 lên 135, Chess từ 622 lên 8.227, Accidents từ 31 lên 529 và T10I4D100K từ 10 lên 60. Trung vị thời gian/cấp phát/RSS nằm trong từng tệp `*_summary.csv`.

Trên Retail và T10I4D100K thưa, danh sách TID dạng vector đã sắp thường nhanh hơn và cấp phát ít bộ nhớ hơn BitVector. Trên Chess và Accidents dày, BitVector nhanh hơn đáng kể và cấp phát ít hơn. Kết quả cho thấy lựa chọn cách biểu diễn phụ thuộc mật độ dữ liệu; không thể kết luận bitset luôn vượt trội.

Thời gian trung vị tiêu biểu (vector / BitVector):

| Bộ dữ liệu | `minsup` cao nhất đã đo | `minsup` thấp nhất đã đo | Diễn giải |
|---|---:|---:|---|
| Retail | 0,0571 / 0,2535 giây tại 2.000 | 0,0895 / 0,2613 giây tại 1.000 | Vector nhanh hơn khoảng 3–4 lần trên dữ liệu thưa này. |
| Chess | 0,0139 / 0,00315 giây tại 2.877 | 0,2154 / 0,00421 giây tại 2.557 | BitVector nhanh hơn khoảng 4–51 lần khi số đầu ra tăng. |
| Accidents | 0,604 / 0,571 giây tại 306.165 | 3,112 / 0,572 giây tại 238.128 | BitVector từ gần ngang bằng đến nhanh hơn khoảng 5,4 lần ở ngưỡng thấp. |
| T10I4D100K | 0,0402 / 0,0742 giây tại 5.000 | 0,1104 / 0,1577 giây tại 3.000 | Vector vẫn nhanh hơn trên dữ liệu tổng hợp thưa này. |

Đây là số đo phụ thuộc máy và runtime; xem mọi lần lặp ở `*_variants.csv` và trung vị ở `*_summary.csv` trước khi kết luận.

Thời gian/bộ nhớ do SPMF báo được ghi riêng trong `spmf_correctness.csv`. Accidents có số đo bộ nhớ SPMF cao trong môi trường này (khoảng 1,28–3,79 GB tại các ngưỡng được chọn). Đây là số liệu do SPMF/JVM báo, không được đồng nhất với RSS đỉnh của tiến trình Julia.

## Quy trình đo khả năng mở rộng

`retail_scalability.csv` dùng hoán vị ngẫu nhiên có seed cố định (`seed=2026`) và các mẫu giao dịch lồng nhau ở mức 10%, 25%, 50%, 75% và 100%. Với mỗi tập con, `minsup = ceil(0,10 × số giao dịch trong tập con)`. Cách đặt này giữ tỷ lệ support không đổi trong khi giao diện dòng lệnh vẫn nhận `minsup` là số giao dịch tuyệt đối. CSV lưu cả ngưỡng tuyệt đối và seed. Trên Retail, thời gian trung vị của vector tăng từ khoảng 4,1 ms với 8.817 giao dịch lên 58,4 ms với 88.162 giao dịch; BitVector tăng từ khoảng 9,8 ms lên 255 ms.

## Thử nghiệm độ rộng giao dịch

`run_width_experiment.jl` giữ cố định 20.000 giao dịch, 1.000 item có thể có và `minsup=200`; độ rộng giao dịch được sinh ở các mức 10, 20, 40 và 80 với seed xác định từ 2026. Kết quả nằm trong `transaction_width.csv`. Thời gian trung vị vector tăng từ khoảng 0,28 giây ở độ rộng 10 lên 7,93 giây ở độ rộng 80; BitVector tăng từ khoảng 0,18 lên 0,70 giây. Số itemset đầu ra tăng từ 513 lên 1.000 ở độ rộng 20 rồi giữ nguyên. Do đó, so sánh độ rộng 20/40/80 giữ nguyên số đầu ra trong khi kích thước đầu vào cho phép giao tăng. Cần xem xét đồng thời thời gian và số đầu ra.

## Hướng tối ưu tiếp theo

1. Chọn biểu diễn tập TID thích ứng theo mật độ/kích thước đo được: dùng vector cho tập thưa và BitVector cho tập dày/dài; xác định ngưỡng chuyển đổi bằng thực nghiệm trên từng máy và kiểm tra kết quả tương đương tuyệt đối.
2. Giảm cấp phát trên nhánh BitVector bằng cách tái sử dụng vùng đệm giao hoặc thiết kế pool bitset có quản lý chặt. Accidents cho thấy BitVector giảm đáng kể số byte cấp phát so với vector, nhưng tổng cấp phát vẫn tăng theo số giao dịch và độ sâu đệ quy.
3. Với dữ liệu thưa, thử phép giao kiểu galloping khi độ dài hai TID-list chênh lệch lớn; giữ phép giao hai con trỏ hiện tại làm baseline và so trên cùng fixture kiểm thử.

Đây là hướng thử nghiệm tiếp theo, không phải tính năng đã triển khai.

## Chạy thử luật giỏ hàng

Ứng dụng UCI Online Retail có 20.136 giỏ hóa đơn sau các bộ lọc đã mô tả. Với `minsup=500` và `minconf=0,3` (đều tính cả trường hợp đúng ngưỡng), Eclat tìm 231 itemset phổ biến và 78 luật. Trong 10 luật có lift cao nhất có các mặt hàng tách trà Regency; lift lớn nhất xấp xỉ 18,55. Diễn giải là mối liên hệ đồng mua, không phải quan hệ nhân quả.

## Ứng dụng k-mer protein

`data/application/hemoglobin/hemoglobin_mammals.fasta` cố định tám bản ghi UniProtKB/Swiss-Prot đã duyệt (3 alpha và 5 beta) từ người, bò, bò yak hoang dã và chuột. Mã băm snapshot được ghi trong README dữ liệu. Mỗi protein là một giao dịch; mỗi bộ ba k-mer chuẩn phân biệt là một item; bỏ qua cửa sổ có amino acid mơ hồ. Với `k=3`, `minsup=2` áp dụng riêng mỗi nhóm và độ dài itemset tối đa bằng 2, lần chạy tạo 448 k-mer phân biệt, 6.779 itemset alpha và 15.402 itemset beta. Kết quả nằm trong `hemoglobin_k3_minsup2/`.

Một số bộ ba phân biệt nhóm gồm `AAW` (alpha 3/3, beta 0/5) và `AHG` (alpha 0/3, beta 5/5). Đây chỉ là mô tả snapshot nhỏ và mất cân bằng; tỷ lệ support không phải ước lượng quần thể, còn sự đồng xuất hiện của k-mer không chứng minh chức năng sinh hóa hay quan hệ nhân quả. Giới hạn cặp tránh liệt kê số lượng tập con tăng theo hàm mũ trên chuỗi bảo tồn cao; API Eclat vẫn không giới hạn độ dài theo mặc định trong các trường hợp khác.
