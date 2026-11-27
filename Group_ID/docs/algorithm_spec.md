# Eclat: đặc tả triển khai của nhóm

## Định nghĩa

Cho cơ sở giao dịch `D = {T1, ..., TN}` và ngưỡng nguyên dương `minsup`. Support của itemset `X` là số giao dịch chứa toàn bộ item trong `X`. `X` là phổ biến khi `support(X) >= minsup`. Cài đặt dùng support tuyệt đối; giao dịch trùng vẫn có TID riêng.

Với mỗi item `i`, vertical TID-list `T(i)` chứa các TID của giao dịch có `i`. Do TID được đọc theo thứ tự tăng dần, danh sách này cũng tăng dần. Một prefix class `(P, E)` giữ prefix itemset `P` và các cặp `(i, T(P union {i}))` theo item `i` tăng dần.

## Giả mã

```text
ECLAT(D, minsup, max_len = infinity):
    kiểm tra minsup > 0 và max_len > 0
    khởi tạo vertical[item] = danh sách TID rỗng

    với mỗi giao dịch T có TID tăng dần:
        loại item trùng trong T và sắp item tăng dần
        với mỗi item i trong T:
            nối TID hiện tại vào vertical[i]

    E = [(i, vertical[i]) cho các item i tăng dần
         nếu support(vertical[i]) >= minsup]
    OUTPUT = rỗng
    MINE-PREFIX([], E, minsup, max_len, OUTPUT)
    sắp OUTPUT theo thứ tự từ điển của dãy item
    trả OUTPUT

MINE-PREFIX(P, E, minsup, max_len, OUTPUT):
    với j từ 1 đến độ dài(E):
        (i, L) = E[j]
        X = P nối i
        thêm (X, support(L)) vào OUTPUT
        nếu độ dài(X) >= max_len: tiếp tục item kế

        CHILD = rỗng
        với mỗi (q, R) nằm sau j trong E:
            C = INTERSECT(L, R)
            nếu support(C) >= minsup:
                thêm (q, C) vào CHILD
        nếu CHILD không rỗng:
            MINE-PREFIX(X, CHILD, minsup, max_len, OUTPUT)
```

`INTERSECT` của baseline vector là phép trộn hai danh sách TID đã sắp xếp bằng hai con trỏ. Biến thể BitVector lưu một bit cho mỗi giao dịch, giao bằng AND theo từng word. Hai cách biểu diễn đi qua cùng prefix classes và phải trả cùng itemset/support.

## Lý do đúng và tỉa nhánh

Vertical list cho itemset `X` bằng giao TID của các item trong `X`; độ dài list (hoặc số bit bật) chính là support. Khi nối `q` vào prefix `P union {i}`, support của ứng viên là `T(P union {i}) intersect T(P union {q})`. Vì support không tăng khi thêm item, ứng viên có support dưới `minsup` không thể sinh một tập mở rộng phổ biến, nên được loại khỏi prefix class tiếp theo. Chỉ mở rộng với item đứng sau `i` tạo một thứ tự chuẩn, tránh sinh lặp itemset. Việc ghi mọi node được thăm bảo đảm kết quả chứa cả frequent itemset không maximal.

Support bằng đúng ngưỡng vẫn được giữ. `max_len` là giới hạn tùy chọn để ứng dụng có thể giới hạn kích thước mẫu; mặc định không giới hạn nên giữ đầy đủ hành vi FIM. Item trùng trong một giao dịch chỉ đóng góp một lần; các giao dịch trùng nhau vẫn đóng góp các TID khác nhau.

## Chi phí tính toán

Gọi `S` là tổng số item phân biệt trong các giao dịch sau chuẩn hóa, `N` là số giao dịch, `m` là số item frequent đơn, và `K` là số itemset được xuất. Chuẩn hóa từng giao dịch bằng sắp xếp tốn tổng cộng tối đa `O(sum_t |T_t| log |T_t|)`; dựng vertical lists tốn `O(S)` thời gian và `O(S)` phần tử TID. Một phép giao vector tốn `O(|L| + |R|)` thời gian và tối đa `O(min(|L|, |R|))` bộ nhớ cho kết quả. BitVector dùng xấp xỉ `N` bit cho mỗi TID-set; AND chạy trên các word của bitset, còn support cần đếm bit bật.

Thời gian khai thác phụ thuộc vào số ứng viên được duyệt, kích thước các TID-set và số giao cần thực hiện; trong trường hợp xấu nhất có thể có `2^m - 1` itemset. Nếu giới hạn độ dài `L`, số itemset đầu ra tối đa là `sum_{r=1}^{min(L,m)} binomial(m,r)`. Vì vậy giảm minsup hoặc tăng độ dày dữ liệu có thể làm chi phí tăng mạnh. Đây là cận theo không gian đầu ra, không phải dự đoán thời gian thực tế; benchmark của repo đo riêng từng dataset/threshold.

## Tham khảo

Mohammed J. Zaki, “Scalable Algorithms for Association Mining,” *IEEE Transactions on Knowledge and Data Engineering*, vol. 12, no. 3, pp. 372–390, 2000, doi: [10.1109/69.846291](https://doi.org/10.1109/69.846291).