# Dữ liệu ứng dụng phân tích giỏ hàng

Nguồn: UCI Machine Learning Repository, [Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail), DOI `10.24432/C5BW33`, giấy phép CC BY 4.0. Dữ liệu ghi các dòng hóa đơn bán lẻ trực tuyến và gồm các trường `InvoiceNo`, `StockCode`, `Description`, `Quantity`. Workbook gốc và các tệp giao dịch/bản đồ sinh ra không được commit; notebook `notebooks/demo.ipynb` tải nguồn và tạo lại chúng.

## Định nghĩa giao dịch

- Mỗi hóa đơn (`InvoiceNo`) là một giao dịch.
- Loại các dòng thiếu mã hóa đơn, mã hàng, mô tả hoặc số lượng.
- Loại mã hóa đơn bắt đầu bằng `C` (hóa đơn hủy) và dòng có `Quantity <= 0` (hàng trả lại/số lượng không dương).
- Mỗi sản phẩm xuất hiện tối đa một lần trong một hóa đơn, không phụ thuộc số lượng mua.
- Sắp xếp các `StockCode` phân biệt theo thứ tự xác định và gán mã item nguyên bắt đầu từ 1. Nếu một mã có nhiều mô tả, dùng mô tả không rỗng phổ biến nhất; khi hòa, dùng thứ tự ổn định của pandas.
- Gom các dòng còn lại theo hóa đơn, sắp mã trong từng giao dịch và chỉ giữ giỏ hàng không rỗng.

Tiền xử lý cục bộ tạo 20.136 giao dịch hóa đơn và 3.925 mã item. Các số này khác tổng số dòng trong workbook nguồn vì ứng dụng xem mỗi hóa đơn là một giỏ hàng và loại hóa đơn hủy/số lượng không dương. Khi diễn giải `minsup` tuyệt đối, báo cáo phải dùng số giao dịch sau bước tiền xử lý này.

Tham số chạy thử: `minsup=500` giao dịch, giữ itemset support bằng ngưỡng, `minconf=0.3`. Eclat tìm được 231 itemset phổ biến và 78 luật đạt minconf. Mười luật có lift cao nhất được lưu trong `results/online_retail_top10_minconf_0.3_minsup_500.txt`.

Đây là kết quả chạy thử, không phải kết luận nhân quả. Lift đo mức đồng xuất hiện so với giả định độc lập, không chứng minh mua một sản phẩm gây ra việc mua sản phẩm khác. Khi trích dẫn, ghi nguồn UCI, các bước tiền xử lý và giấy phép dữ liệu.
