# Dữ liệu toy và đầu ra tham chiếu

`toy_transactions.txt` có năm giao dịch. Với `minsup = 2` tuyệt đối, SPMF Eclat v2.65 (trong JAR phát hành chính thức SPMF v2.69) được chạy với ngưỡng `30%`, tương ứng ngưỡng tuyệt đối 2 trên năm giao dịch. Kết quả được lưu trong `spmf_eclat_minsup2.txt`.

Đầu ra CLI của dự án được chuẩn hóa, sau đó so sánh từng itemset và support với SPMF: khớp 7/7 itemset, không có sai khác. Bài tập vẫn yêu cầu đối chiếu trên các bộ dữ liệu chuẩn; fixture này chỉ xác minh trường hợp toy và các quy ước biên.
