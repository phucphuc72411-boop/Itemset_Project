% Cài đặt và đánh giá thuật toán Eclat bằng Julia
% Nhóm: [Điền tên nhóm] — Thành viên: [Điền họ tên và MSSV]
% Bản thảo để nhóm hiệu đính

<div id="abstract">

<h1>Tóm tắt</h1>

<p>Khai thác tập phổ biến (Frequent Itemset Mining, FIM) tìm các tổ hợp item xuất hiện đồng thời trong một tập giao dịch với tần suất không thấp hơn ngưỡng cho trước. Báo cáo trình bày một bản cài đặt Eclat bằng Julia, xây dựng từ mô tả thuật toán của Zaki, sử dụng biểu diễn dọc bằng danh sách mã giao dịch (TID-list). Bản chuẩn giao hai danh sách TID đã sắp; biến thể tối ưu dùng vector bit (BitVector). Nhóm kiểm thử bằng oracle vét cạn trên năm cơ sở dữ liệu nhỏ và đối chiếu từng itemset/support với SPMF trên bốn bộ dữ liệu chuẩn ở năm ngưỡng, đạt khớp 20/20 cấu hình. Thực nghiệm đo thời gian, số itemset, cấp phát bộ nhớ, RSS đỉnh tiến trình, khả năng mở rộng theo số giao dịch và ảnh hưởng độ rộng giao dịch. Kết quả cho thấy vector TID có lợi trên hai bộ dữ liệu thưa, trong khi BitVector vượt trội trên Chess và Accidents dày; do đó không có một biểu diễn tốt nhất cho mọi dữ liệu. Hai ứng dụng dùng cùng mã khai thác của nhóm: luật kết hợp trên UCI Online Retail và motif k-mer trên hemoglobin alpha/beta. Báo cáo nhấn mạnh cách diễn giải mô tả, giới hạn mẫu, khả năng tái lập và sự khác nhau giữa các chỉ số bộ nhớ.</p>

<p><strong>Từ khóa—</strong> Eclat, tập phổ biến, TID-list, BitVector, luật kết hợp, k-mer, benchmark.</p>

</div>

# I. Giới thiệu

Một giao dịch bán hàng thường chứa nhiều sản phẩm; một chuỗi sinh học chứa nhiều đoạn con; một bản ghi sự kiện có thể đồng thời mang nhiều thuộc tính. Trong các bài toán này, câu hỏi cơ bản là tập con nào của các item xuất hiện lặp lại trong nhiều giao dịch. Khai thác tập phổ biến trả lời câu hỏi bằng cách tìm mọi itemset có support không nhỏ hơn một ngưỡng. Kết quả có thể dùng làm đầu vào sinh luật kết hợp, phân tích đồng mua hoặc dò mẫu, nhưng bản thân tần suất không khẳng định nguyên nhân hay ý nghĩa chức năng.

Đồ án chọn Eclat vì thuật toán dùng cơ sở dữ liệu dọc và mở rộng itemset qua các lớp tương đương tiền tố. Thay vì quét lại toàn bộ cơ sở dữ liệu để đếm từng ứng viên, Eclat lưu danh sách mã giao dịch (transaction identifier, TID) chứa mỗi item; support của một itemset được tính bằng kích thước giao của các danh sách tương ứng [1]. Cách nhìn này làm rõ mối quan hệ giữa cấu trúc dữ liệu, phép giao và số ứng viên cần duyệt. Nó cũng tạo điều kiện so sánh một biểu diễn thưa dạng vector với biểu diễn bitset đặc, mà vẫn giữ cùng chiến lược tìm kiếm.

Các đóng góp được đánh giá trong phạm vi mã nguồn hiện tại gồm: (1) cài đặt Julia độc lập, có chuẩn hóa đầu vào SPMF, CLI và đầu ra support; (2) kiểm thử bằng oracle vét cạn và đối chiếu SPMF; (3) đo vector TID và BitVector trên bốn benchmark; (4) đo khả năng mở rộng/độ rộng giao dịch; và (5) hai ứng dụng nhỏ có bước biến đổi dữ liệu được ghi lại. Mã tham chiếu SPMF chỉ được dùng để kiểm tra kết quả; không dùng thư viện khai thác tập phổ biến có sẵn để tạo kết quả ứng dụng.

Bố cục báo cáo như sau. Mục II định nghĩa bài toán và đặt Eclat trong bối cảnh một số phương pháp liên quan. Mục III giải thích thiết kế và độ phức tạp. Mục IV mô tả dữ liệu, môi trường và giao thức. Mục V phân tích kết quả đo. Mục VI trình bày hai ứng dụng. Mục VII thảo luận tính hợp lệ, giới hạn và hướng tiếp tục; Mục VIII kết luận.

# II. Nền tảng và công trình liên quan

## A. Định nghĩa

Cho tập item `I` và cơ sở dữ liệu gồm `N` giao dịch `D = {T₁, T₂, …, Tₙ}`, trong đó mỗi giao dịch `Tⱼ ⊆ I`. Với itemset `X ⊆ I`, support tuyệt đối được định nghĩa:

**sup(X) = |{Tⱼ ∈ D : X ⊆ Tⱼ}|.**

`sup(X)` là số giao dịch chứa mọi item trong `X`; `N` là tổng số giao dịch; `|·|` là số phần tử của tập. Itemset phổ biến khi `sup(X) ≥ minsup`, trong đó `minsup` là ngưỡng support tối thiểu tính theo số giao dịch nguyên dương. Cài đặt này không nhận ngưỡng tỷ lệ; do vậy kết quả có thể kiểm tra trực tiếp bằng số lần xuất hiện. Nếu `minsup > N`, kết quả hợp lệ là tập rỗng.

Support có tính phản đơn điệu theo quan hệ bao hàm: nếu `X ⊆ Y` thì `sup(Y) ≤ sup(X)`. Tính chất này là cơ sở để tỉa nhánh: một itemset không phổ biến không thể có tập mở rộng phổ biến. Eclat dùng tính chất đó khi quyết định có đưa một phép mở rộng vào lớp tiền tố kế tiếp hay không.

## B. Tìm kiếm dọc và Eclat

Zaki mô tả các thuật toán khai thác theo biểu diễn dọc và tìm kiếm trên các lớp tương đương [1]. Với mỗi item `i`, danh sách `T(i)` gồm các TID của giao dịch chứa `i`. Danh sách itemset `X` là giao của danh sách các item thành phần:

**T(X) = ⋂ᵢ∈X T(i),     sup(X) = |T(X)|.**

`T(X)` là tập TID của những giao dịch chứa toàn bộ `X`; ký hiệu giao `⋂` biểu thị phần chung giữa các TID-list. Khi đang có hai itemset cùng tiền tố, có thể nối item còn lại bằng cách giao hai TID-list. Nhờ TID được đọc theo thứ tự tăng, bản vector của phép giao có thể thực hiện bằng hai con trỏ tuyến tính theo tổng độ dài hai danh sách.

Các thuật ngữ được dùng thống nhất trong báo cáo: **TID** (transaction identifier, mã giao dịch); **TID-list** (danh sách TID); **prefix class** (lớp tiền tố, nhóm các mở rộng chung tiền tố); **support** (độ hỗ trợ); **minsup** (ngưỡng support tối thiểu); **BitVector** (vector bit); **baseline** (bản chuẩn để so sánh); **benchmark** (bộ dữ liệu chuẩn); **runtime** (thời gian chạy); **peak RSS** (RSS đỉnh của tiến trình); và **lift** (mức tăng liên kết so với giả định độc lập).

Eclat sắp thứ tự item một lần, sau đó mở rộng mỗi prefix class theo thứ tự đó. Với từng mở rộng đủ support, thuật toán ghi itemset và support, tạo các giao TID cho những item đứng sau, rồi đệ quy nếu lớp con không rỗng. Ghi tất cả nút phổ biến được thăm bảo đảm đầu ra có cả itemset phổ biến không cực đại; thuật toán không chỉ trả về maximal itemsets.

## C. Phương pháp liên quan

FP-Growth là phương pháp khác để tìm tập phổ biến: nó nén dữ liệu vào cây FP-tree và phát triển các mẫu mà không tạo tập ứng viên theo kiểu Apriori [2]. Phương pháp này minh họa một hướng thiết kế khác với các lần giao TID-list của Eclat; báo cáo không so sánh trực tiếp hiệu năng FP-Growth vì phạm vi cài đặt không bao gồm thuật toán đó.

CHARM khai thác tập đóng bằng các quan hệ giữa tidset và phép mở rộng [3]. Tập đóng và mọi tập phổ biến là hai dạng đầu ra khác nhau; vì vậy CHARM được nhắc như bối cảnh thuật toán dọc, không phải implementation thay thế trong các phép đo. Borgelt tổng quan các khái niệm, không gian tìm kiếm, tính chất tỉa và những cách giảm đầu ra của khai thác tập phổ biến [4]. Các công trình này giúp đặt lựa chọn Eclat vào bối cảnh nhưng không được dùng làm mã nguồn.

## D. Sinh luật kết hợp

Từ itemset phổ biến, luật `X → Y` được tạo khi `X ∩ Y = ∅` và `X ∪ Y` phổ biến. Độ tin cậy (confidence) và lift được định nghĩa:

**conf(X → Y) = sup(X ∪ Y) / sup(X),**

**lift(X → Y) = conf(X → Y) / (sup(Y) / N).**

`sup(X ∪ Y)` là số giao dịch chứa cả hai vế; `sup(X)` là số giao dịch chứa tiền đề; `sup(Y)/N` là tỷ lệ giao dịch chứa hệ quả. Confidence đo tỷ lệ giao dịch có `Y` trong nhóm đã có `X`; lift chuẩn hóa confidence theo tỷ lệ nền của `Y`. Lift lớn hơn 1 thể hiện đồng xuất hiện cao hơn mức độc lập ước tính, nhưng không suy ra quan hệ nhân quả.

# III. Thiết kế và cài đặt

## A. Quy ước đầu vào và cấu trúc dữ liệu

Mỗi dòng không rỗng trong tệp văn bản là một giao dịch; item là số nguyên cách nhau bằng khoảng trắng. Item lặp trong cùng giao dịch được loại bỏ, vì một giao dịch chỉ đóng góp một lần cho support của item đó. Hai dòng giao dịch giống hệt nhau vẫn có TID khác nhau và được tính riêng. TID bắt đầu từ 1, tăng theo thứ tự các dòng hợp lệ. Item và itemset đầu ra được chuẩn hóa theo thứ tự số tăng dần; kết quả cuối được sắp từ điển để so sánh tái lập.

Đối với bản chuẩn, bảng dọc là ánh xạ từ item sang `Vector{Int}` chứa TID đã sắp. Lớp tiền tố là vector các cặp `item => TID-list`. Danh sách TID có thể dài gần bằng `N` trên dữ liệu dày nhưng rất ngắn trên dữ liệu thưa. Trong biến thể BitVector, mỗi item có một vector bit chiều dài `N`; bit thứ `j` bằng 1 nếu giao dịch `j` chứa item đó. Support tính bằng số bit bật.

Hai phiên bản dùng chung quá trình tạo prefix class và cùng điều kiện support. Chỉ cấu trúc tidset và phép giao khác nhau. Điều này giúp so sánh biểu diễn trên cùng input và cùng thứ tự duyệt, đồng thời kiểm tra rằng cả hai trả cùng tập itemset/support.

## B. Giả mã do nhóm diễn giải

```text
ECLAT(D, minsup):
    chuẩn hóa giao dịch; xây TID-list dọc cho từng item
    E ← các item có support ≥ minsup, theo thứ tự tăng
    MINE([], E)

MINE(prefix, lớp):
    lần lượt xét (i, TID-list) trong lớp
        X ← prefix nối i
        xuất X cùng support(TID-list)
        tạo lớp con rỗng
        với mỗi item đứng sau i:
            G ← giao hai TID-list liên quan
            nếu support(G) ≥ minsup:
                thêm item và G vào lớp con
        nếu lớp con không rỗng:
            MINE(X, lớp con)
```

Giả mã nêu các bước chính, không mô tả chi tiết cú pháp Julia. `prefix` là tiền tố hiện tại; `i` là item được nối; `G` là giao ứng viên; `E` là các item đơn phổ biến. Thứ tự tăng bảo đảm mỗi itemset có một thứ tự chuẩn duy nhất. Trước khi đệ quy, chỉ giữ các giao đạt ngưỡng để áp dụng tính phản đơn điệu. Giới hạn độ dài tối đa là tham số tùy chọn của API; mặc định không giới hạn.

## C. Tính đúng đắn và biên

Sau khi chuẩn hóa giao dịch, `T(i)` chứa đúng một TID cho mỗi giao dịch có `i`. Giả sử prefix class chứa đúng danh sách giao dịch hỗ trợ từng itemset. Khi nối `q`, giao hai danh sách chỉ giữ TID có mặt ở cả hai itemset cha, tức chính xác các giao dịch chứa prefix mở rộng; vì vậy support là độ dài giao (hoặc số bit bật). Nếu support nhỏ hơn `minsup`, mọi tập mở rộng tiếp theo cũng có support không lớn hơn và không thể phổ biến. Nếu đạt ngưỡng, ứng viên được giữ để mở rộng. Quy nạp theo kích thước itemset cho thấy thuật toán ghi đúng mọi itemset phổ biến được duyệt.

Support bằng đúng ngưỡng được giữ bằng điều kiện `>=`. `minsup ≤ 0`, `max_len ≤ 0` và token không phải số nguyên phải gây lỗi rõ ràng. Dữ liệu rỗng hoặc ngưỡng lớn hơn số giao dịch cho đầu ra rỗng. Các kiểm thử tập trung vào giao dịch rỗng, item trùng, support sát ngưỡng, định dạng sai và đầu vào mà kết quả có thể tính bằng tay.

## D. Chi phí tính toán

Gọi `S = Σⱼ |Tⱼ|` là tổng số item trong giao dịch sau loại trùng, `N` là số giao dịch, `m` là số item đơn phổ biến, `K` là số itemset đầu ra, `Lₐ` và `Lᵦ` là độ dài hai TID-list cần giao. Chuẩn hóa từng giao dịch bằng sắp xếp tốn tối đa `O(Σⱼ |Tⱼ| log |Tⱼ|)`; dựng TID-list tốn `O(S)` thời gian và `O(S)` phần tử TID.

Phép giao hai vector TID đã sắp chạy `O(Lₐ + Lᵦ)` thời gian, dùng tối đa `O(min(Lₐ,Lᵦ))` phần tử cho danh sách kết quả. BitVector lưu xấp xỉ `N` bit cho mỗi itemset được tạo; phép AND cần quét `ceil(N / w)` từ máy, với `w` là số bit trên một từ, rồi đếm bit bật để lấy support. BitVector có chi phí cố định theo `N`, kể cả khi tidset thưa; vector chỉ lưu các TID đang hiện diện.

Không có cận đa thức tổng quát theo số item: trường hợp xấu nhất có thể xuất `2ᵐ − 1` itemset khác rỗng. Khi giới hạn độ dài `ℓ`, số itemset đầu ra tối đa `Σᵣ₌₁^min(ℓ,m) C(m,r)`. Chi phí thực tế còn phụ thuộc số prefix class, kích thước tidset ở từng độ sâu và số giao cần tạo. Vì vậy giảm `minsup` có thể làm tăng đồng thời số đầu ra lẫn số phép giao; benchmark cần báo cả cấu hình và output size.

## E. Quyết định triển khai và kiểm thử

Chuẩn hóa giao dịch tại thời điểm dựng cấu trúc dọc giúp bảo đảm mỗi item chỉ xuất hiện tối đa một lần trong một TID-list. Nếu không loại lặp trong giao dịch, cùng một TID có thể bị thêm nhiều lần vào vector và phép giao sẽ không còn diễn giải đúng support theo số giao dịch. Sắp xếp TID theo thứ tự đọc cho phép dùng phép giao hai con trỏ, không cần tạo hash-set trung gian cho từng ứng viên. Sắp item tăng dần còn giúp các tiền tố có quy ước sinh duy nhất, thuận lợi cho so sánh và kiểm thử.

Hai cách biểu diễn được giữ trong cùng module khai thác nhưng gọi qua các phép giao và support có kiểu cụ thể. Điều này tách quyết định thuật toán tìm kiếm khỏi quyết định lưu tidset. Tuy nhiên, BitVector không chỉ thay “vector” trong cùng cấu trúc: nó phải dành một bit cho từng giao dịch và tạo vector kết quả cho các giao. Trên dữ liệu thưa, số bit không hiện diện vẫn có chi phí cố định; trên dữ liệu dày, các phép AND theo từ máy có thể xử lý nhiều membership cùng một bước.

Suite gồm test scaffold, test Eclat vector, chuẩn hóa đầu vào, năm cơ sở dữ liệu oracle nhỏ, I/O SPMF, luật kết hợp, parser FASTA/k-mer, CLI protein và kiểm tra nhanh benchmark. Oracle vét cạn trên fixture nhỏ hữu ích vì kết quả kỳ vọng không dùng lại logic prefix của Eclat. SPMF cung cấp đối chiếu độc lập trên benchmark lớn hơn. Hai loại kiểm tra bổ trợ nhau: oracle cho trường hợp biên có thể kiểm soát; SPMF cho phạm vi thực nghiệm rộng nhưng phụ thuộc cấu hình ngưỡng và parser tham chiếu.

Quy ước support là số nguyên tuyệt đối cũng là lựa chọn quan trọng. SPMF nhận phần trăm; đối với `N` giao dịch và ngưỡng `k`, phép đổi trung tâm khoảng phần trăm được chọn trong khoảng `(k−1)/N < p ≤ k/N`. Dùng `100(k−0,5)/N` tránh truyền đúng biên phần trăm, nhưng vẫn cần xác minh support đầu ra để phát hiện khác biệt làm tròn. Với `k>N`, mã nhóm trả rỗng theo định nghĩa và không cần gọi SPMF. Quy trình này giúp đối chiếu ngưỡng mà không thay đổi giao diện CLI của dự án.

# IV. Thiết kế thực nghiệm

## A. Môi trường và tái lập

Các benchmark được đo trên MSI Pulse GL66 11UDK, CPU Intel Core i7-11800H với 16 luồng logic, RAM 15,71 GiB. Số đo chính dùng Julia 1.12.6 qua Juliaup; kiểm tra notebook ghim Julia 1.11.4. SPMF tham chiếu là JAR phát hành v2.69, thuật toán Eclat bên trong báo v2.65, chạy với Eclipse Temurin JRE 25.0.5.1. Tệp benchmark có nguồn, thống kê, SHA-256 và ghi chú sai khác trong `data/benchmark/README.md`; tệp dữ liệu lớn không được commit.

Bốn bộ dữ liệu được chọn vì thống kê khớp đề bài. Retail có 88.162 giao dịch, 16.470 item, độ rộng trung bình 10,306; Chess có 3.196 giao dịch, 75 item, độ rộng 37; Accidents có 340.183 giao dịch, 468 item, độ rộng 33,808; T10I4D100K có 100.000 giao dịch, 870 item, độ rộng 10,102. Mushroom không đưa vào phân tích chính do mirror hiện có 8.416 giao dịch trong khi đề bài ghi 8.124.

| Bộ dữ liệu | Giao dịch | Item phân biệt | Độ rộng TB | Đặc điểm trong thí nghiệm |
|---|---:|---:|---:|---|
| Retail | 88.162 | 16.470 | 10,306 | Dữ liệu thực, thưa |
| Chess | 3.196 | 75 | 37,000 | Dày, ít item nhưng giao dịch dài |
| Accidents | 340.183 | 468 | 33,808 | Quy mô lớn, dày |
| T10I4D100K | 100.000 | 870 | 10,102 | Dữ liệu tổng hợp, thưa |

**Bảng IV.** Thống kê dữ liệu benchmark sau khi xác minh tệp cục bộ. Độ rộng TB là số item trung bình trong mỗi giao dịch; con số dùng dấu phẩy thập phân trong báo cáo.

Mỗi benchmark dùng năm mức `minsup` và ba lần lặp cho hai biểu diễn. So sánh với SPMF được thực hiện trên cả bốn bộ và năm mức, sau khi chuẩn hóa đầu ra thành ánh xạ itemset → support. Vì giao diện SPMF nhận tỷ lệ phần trăm còn mã nhóm nhận số đếm tuyệt đối `k`, phép chạy đối chiếu dùng `p = 100(k − 0,5)/N` để tránh sai số đúng biên; sau đó kiểm tra support trên đầu ra. Bốn benchmark có 20 cấu hình tổng cộng.

| Bộ dữ liệu | Các mức `minsup` tuyệt đối, từ cao xuống thấp |
|---|---|
| Retail | 2.000, 1.750, 1.500, 1.250, 1.000 |
| Chess | 2.877, 2.796, 2.717, 2.637, 2.557 |
| Accidents | 306.165, 289.156, 272.146, 255.137, 238.128 |
| T10I4D100K | 5.000, 4.500, 4.000, 3.500, 3.000 |

**Bảng V.** Dãy ngưỡng dùng cho so sánh thời gian, output và bộ nhớ. Các ngưỡng tuyệt đối khác nhau giữa dataset vì kích thước và phân bố support khác nhau; không dùng chúng để so trực tiếp mật độ giữa các bộ.

## B. Các phép đo

Thời gian thuật toán, tổng byte cấp phát và RSS đỉnh của tiến trình được ghi riêng. Bộ chạy mở một tiến trình Julia mới cho từng biến thể/lần lặp; vì vậy peak RSS gồm overhead runtime/biên dịch và không phải chỉ riêng bộ nhớ của thuật toán. `allocated_bytes` là tổng lượng cấp phát trong vùng đo, không phải peak RAM. SPMF báo bộ nhớ riêng từ JVM, nên không so trực tiếp hai giá trị như cùng một thước đo.

Thử nghiệm scalability lấy mẫu giao dịch lồng nhau 10%, 25%, 50%, 75%, 100% với seed 2026; `minsup` bằng ceiling của 10% số giao dịch mỗi tập con để giữ tỷ lệ support. Thử nghiệm độ rộng giữ 20.000 giao dịch, 1.000 item tiềm năng và `minsup=200`, sinh độ rộng 10, 20, 40, 80 với seed xác định. Mọi số liệu chi tiết, số lần lặp và giá trị cấu hình được lưu trong CSV dưới `results/`.

# V. Kết quả và phân tích

## A. Độ đúng so với SPMF

Năm cơ sở dữ liệu nhỏ được kiểm thử với oracle vét cạn độc lập, qua 10/10 trường hợp kiểm tra kết quả. Bên cạnh đó, ma trận benchmark đối chiếu SPMF đạt 20/20 cấu hình, không itemset hoặc support nào sai khác. Kiểm thử toy riêng khớp 7/7 itemset. Các phép kiểm thử bao phủ I/O, chuẩn hóa và hai ứng dụng; toàn bộ suite hiện có tổng 73 assertion pass. Kết quả này xác nhận đầu ra trên các cấu hình đã thử, không phải chứng minh hình thức cho mọi input.

## B. Thời gian và biểu diễn tidset

Bảng I đưa ra thời gian trung vị tại ngưỡng cao nhất và thấp nhất của mỗi dãy. Hình 1 hiển thị cả năm ngưỡng của từng benchmark và thời gian SPMF do công cụ báo. Trên Retail, vector nhanh hơn BitVector khoảng 4,4 lần ở `minsup=2000` và 2,9 lần ở `minsup=1000`. Retail là dữ liệu thưa: quét danh sách TID hiện diện thường rẻ hơn cấp phát/giao bitset có độ dài bằng số giao dịch.

Trên Chess, BitVector nhanh hơn khoảng 4,4 lần ở `minsup=2877` và 51 lần ở `minsup=2557`. Trên Accidents, hai biến thể gần ngang nhau ở ngưỡng cao, nhưng BitVector nhanh hơn khoảng 5,4 lần ở ngưỡng thấp nhất. T10I4D100K vẫn nghiêng về vector; tại ngưỡng cao nhất vector khoảng 1,85 lần nhanh hơn, còn ở ngưỡng thấp nhất khoảng 1,43 lần. Kết quả phù hợp với dự đoán mật độ, nhưng không xác định một ngưỡng chuyển đổi phổ quát vì thời gian còn chịu ảnh hưởng của số giao dịch, phân bố support, cấp phát và triển khai runtime.

Hai bộ dữ liệu dày có cấu trúc khác nhau. Chess chỉ có 3.196 giao dịch nhưng độ rộng trung bình 37 và ít item phân biệt; Accidents có 340.183 giao dịch, 468 item và độ rộng trung bình gần 34. BitVector thắng cả hai trong các cấu hình đã đo, nhưng không nên gộp “dense” thành một đặc điểm duy nhất: chiều dài tidset, số item phổ biến, số ứng viên và kích thước đầu ra khác nhau. Chẳng hạn ở Accidents, RSS vẫn cao hơn Chess do số giao dịch lớn hơn nhiều, dù phần trăm item trong mỗi giao dịch gần tương đương. Chỉ phân loại theo mật độ tổng quát chưa đủ để chọn thuật toán.

Retail và T10I4D100K đều có độ rộng trung bình xấp xỉ 10, nhưng đây cũng không đảm bảo đường cong giống nhau. Retail có 16.470 item phân biệt trong gần 88 nghìn giao dịch, trong khi dữ liệu tổng hợp có 870 item và 100 nghìn giao dịch. Số item và phân bố support ảnh hưởng đến số singleton đạt ngưỡng và chiều sâu prefix classes. Do đó, biểu đồ runtime phải được đọc cùng bảng profile dữ liệu và output count, không chỉ gắn nhãn “sparse”.

| Bộ dữ liệu | `minsup` cao nhất: vector / BitVector (giây) | `minsup` thấp nhất: vector / BitVector (giây) |
|---|---:|---:|
| Retail | 2.000: 0,0571 / 0,2535 | 1.000: 0,0895 / 0,2613 |
| Chess | 2.877: 0,0139 / 0,00315 | 2.557: 0,2154 / 0,00421 |
| Accidents | 306.165: 0,6040 / 0,5712 | 238.128: 3,1115 / 0,5721 |
| T10I4D100K | 5.000: 0,0402 / 0,0742 | 3.000: 0,1104 / 0,1577 |

**Bảng I.** Thời gian trung vị vector TID và BitVector tại hai đầu của dãy `minsup`. Số liệu theo giây; môi trường đo và CSV đầy đủ được mô tả ở Mục IV.

![Hình 1. Thời gian trung vị theo minsup trên bốn bộ dữ liệu; SPMF là số đo một lần do công cụ báo, hai biến thể Julia là trung vị ba lần chạy.](figures/runtime_by_minsup.png)

## C. Số lượng đầu ra

Hình 2 cho thấy số itemset tăng khi `minsup` giảm. Trên Retail số lượng tăng từ 45 lên 135; Chess từ 622 lên 8.227; Accidents từ 31 lên 529; T10I4D100K từ 10 lên 60. Mức tăng mạnh trên Chess phản ánh dữ liệu dày và số itemset đủ support lớn. Đây là quan hệ giữa ngưỡng và không gian đầu ra của các dãy đo, không phải định luật rằng mọi dữ liệu ở cùng quy mô sẽ tăng theo một tỷ lệ cố định.

Số đầu ra cũng giải thích một phần thời gian. Vector trên Chess tăng từ 0,0139 giây đến 0,2154 giây khi đầu ra tăng hơn mười lần. Trái lại BitVector ở cùng dãy giữ thời gian vài mili giây. Trên Accidents, BitVector thay đổi ít hơn theo ngưỡng trong dãy này, dù số output tăng; cách biểu diễn và mật độ tidset làm giảm chi phí giao lặp. Kết luận hiệu năng cần luôn gắn cùng bộ dữ liệu, ngưỡng và số itemset đã xuất.

![Hình 2. Số lượng itemset phổ biến theo ngưỡng minsup tuyệt đối trên bốn benchmark.](figures/output_by_minsup.png)

## D. Bộ nhớ

Hình 3 trình bày RSS đỉnh tiến trình Julia và bộ nhớ SPMF/JVM theo nhãn riêng. Trên Accidents, BitVector giảm RSS so với vector; tại ngưỡng thấp nhất, trung vị RSS xấp xỉ 634,6 MiB so với 928,5 MiB. Trên Retail, RSS BitVector cao hơn vector (khoảng 474–493 MiB so với 315–319 MiB ở hai đầu dãy). Điều này tương thích với chi phí biểu diễn bitset cho toàn bộ `N` giao dịch trên dữ liệu thưa. Trên Chess, chênh lệch RSS nhỏ so với thời gian; trên T10I4D100K vector có RSS thấp hơn một mức vừa phải.

Không diễn giải RSS như kích thước dữ liệu hoặc bộ nhớ riêng của cấu trúc tidset: số đo có nền runtime và biên dịch. Tổng byte cấp phát cũng khác RSS vì bộ nhớ có thể được tái sử dụng/thu gom. SPMF báo bộ nhớ theo JVM và có số đo lớn trên Accidents (khoảng 1,28–3,79 GB trong các cấu hình đã chạy); không lấy tỷ lệ trực tiếp giữa hai kiểu đo để khẳng định một runtime tiêu thụ ít hơn.

Ở ngưỡng thấp nhất của mỗi dãy, CSV cho thấy sự khác nhau giữa RSS và tổng cấp phát:

| Bộ dữ liệu, `minsup` thấp nhất | RSS vector (MiB) | RSS BitVector (MiB) | Cấp phát vector (MB) | Cấp phát BitVector (MB) |
|---|---:|---:|---:|---:|
| Retail, 1.000 | 318,9 | 492,7 | 86,8 | 286,0 |
| Chess, 2.557 | 299,1 | 284,4 | 230,3 | 16,7 |
| Accidents, 238.128 | 928,5 | 634,6 | 3.316,3 | 738,7 |
| T10I4D100K, 3.000 | 322,1 | 347,2 | 117,7 | 129,2 |

**Bảng VI.** Trung vị RSS đỉnh tiến trình và allocated bytes tại ngưỡng thấp nhất. RSS chia cho `1024²` để đổi sang MiB; allocated bytes chia cho `10⁶` để đổi sang MB. Các phép đổi đơn vị được ghi riêng để không nhập nhằng MiB và MB.

Bảng VI nhấn mạnh vì sao một chỉ số không đủ. Chess cho thấy BitVector vừa giảm tổng cấp phát vừa giảm nhẹ RSS; Retail cho thấy vector giảm đáng kể hai chỉ số so với bitset. Accidents là ví dụ BitVector có lợi ở cả cấp phát và RSS ở ngưỡng thấp, phù hợp với mật độ cao. Trên T10I4D100K, hai kiểu gần nhau hơn, nhưng vector vẫn thấp hơn ở hai số đo này. Các thống kê là trung vị ba lần chạy process mới, không phải dự báo bộ nhớ của mọi môi trường triển khai.

Tổng cấp phát của BitVector trên Retail tăng mạnh do mỗi giao ứng viên cần vector bit cỡ theo số giao dịch, kể cả khi kết quả giao nhỏ. Ngược lại, trên Chess nhiều TID-list dài khiến phép giao vector tạo/cấp phát nhiều phần tử; BitVector xử lý theo các từ bit và rút gọn lượng allocation. Kết quả về cấp phát không tự động đồng nghĩa tốc độ: một phép toán có allocation ít hơn vẫn có thể mất thời gian do khởi tạo bitset, đếm bit hoặc truy cập bộ nhớ. Cần đo cả ba loại đầu ra là thời gian, tổng cấp phát, RSS trước khi đưa ra quyết định triển khai.

Giá trị bộ nhớ SPMF trên hình được lấy từ thông tin JVM mà tiến trình SPMF in ra; không có quy trình hiệu chỉnh giữa heap JVM, RSS hệ điều hành và cách đo `Sys.maxrss()` của Julia. Một số biểu đồ cùng trục số để người đọc nhận biết quy mô, nhưng chú giải phân biệt rõ nguồn đo. Mục tiêu là báo cáo quan sát theo đúng công cụ, không tuyên bố SPMF hoặc Julia “tốt hơn về RAM” từ phép so chưa đồng nhất này. Nếu cần so sánh định lượng nghiêm ngặt hơn, phải chạy cả hai dưới giới hạn heap/quy trình giám sát OS giống nhau và ghi warm-up, GC, runtime, số lần lặp.

![Hình 3. RSS đỉnh tiến trình Julia và bộ nhớ SPMF báo theo minsup; các số đo có phạm vi khác nhau.](figures/memory_by_minsup.png)

## E. Khả năng mở rộng theo số giao dịch

Hình 4 sử dụng các mẫu Retail lồng nhau, giữ tỷ lệ support xấp xỉ 10%. Vector tăng từ khoảng 4,19 ms với 8.817 giao dịch lên 61,7 ms với 88.162 giao dịch, tức khoảng 14,7 lần khi số giao dịch tăng gần 10 lần. BitVector tăng từ 9,85 ms lên 254 ms, khoảng 25,8 lần. Đây là dấu hiệu tăng nhanh hơn tuyến tính trong cấu hình đã đo, đặc biệt với BitVector, nhưng số điểm chỉ là năm và `minsup` tuyệt đối thay đổi theo kích thước tập con. Không khái quát thành quy luật tiệm cận; phép lấy mẫu, số itemset và chi phí khởi tạo đều ảnh hưởng.

![Hình 4. Thời gian trung vị theo số giao dịch trong các tập con Retail lồng nhau, seed 2026.](figures/retail_scalability.png)

## F. Ảnh hưởng của độ rộng giao dịch

Hình 5 biểu diễn thời gian khi độ rộng trung bình tăng từ 10 lên 80 trong dữ liệu tổng hợp. Vector tăng từ khoảng 0,281 giây lên 7,918 giây. BitVector tăng từ khoảng 0,189 giây lên 0,696 giây, sau khi tăng từ 10 lên 20 item mỗi giao dịch thì các mức tiếp theo tăng ít hơn. Số itemset đầu ra lần lượt là 513, 1.000, 1.000 và 1.000; do đó mức 20/40/80 giữ nguyên kích thước output. Kết quả gợi ý BitVector kiểm soát tốt hơn phần chi phí giao khi độ rộng tăng ở fixture này, trong khi vector nhạy với lượng TID phát sinh/giao dịch. Đây vẫn là một cấu hình tổng hợp duy nhất với seed cố định, không đại diện mọi phân bố giao dịch.

Minsup và item universe được giữ cố định để tập trung vào thay đổi độ rộng, nhưng sinh thêm item trong giao dịch cũng thay đổi tần suất biên và các giao cặp. Ở độ rộng 10, số itemset chỉ là 513 nên đường cong chưa cùng kích thước output với các mức còn lại. Từ độ rộng 20 trở đi, số lượng đầu ra là 1.000; phần tăng thời gian vector giữa 20 và 80 vì vậy không thể giải thích bằng output count tăng. Đường BitVector gần như phẳng sau độ rộng 20, song cần tránh kết luận nó luôn có độ phức tạp độc lập với độ rộng: ứng viên và phép giao khác nhau theo dữ liệu sinh, còn đầu ra bị giới hạn bởi 1.000 item đơn/phổ biến. Thí nghiệm này minh họa độ nhạy tương đối của hai implementation trong một setup cố định.

![Hình 5. Thời gian trung vị khi độ rộng giao dịch tổng hợp tăng, với số giao dịch, universe item và minsup cố định.](figures/transaction_width.png)

## G. Hướng tối ưu dựa trên số liệu

Thứ nhất, thử biểu diễn tidset thích ứng: giữ vector cho các danh sách thưa/nhỏ và chuyển sang BitVector khi density hoặc độ dài dự kiến vượt ngưỡng. Ngưỡng phải được ước lượng trên nhiều bộ và máy, có hysteresis/định dạng nhất quán trong cùng một lớp tiền tố, và phải giữ test so khớp chính xác với hai biến thể hiện tại. Kết quả không ủng hộ chọn BitVector mặc định: Retail và T10I4D100K là phản ví dụ rõ.

Thứ hai, giảm cấp phát trung gian. Phép giao vector tạo danh sách mới cho mỗi ứng viên; có thể đánh giá tái sử dụng buffer theo độ sâu đệ quy hoặc pool có quyền sở hữu rõ ràng. Trên Accidents, vector cấp phát khoảng 3,32 GB tổng cộng ở ngưỡng thấp nhất so với khoảng 0,74 GB BitVector; con số này là tổng allocation, không phải peak RSS. Thử nghiệm pool cần đo riêng cả thời gian, tổng cấp phát, RSS, và chắc chắn không làm buffer bị chia sẻ giữa các nhánh còn sử dụng.

Thứ ba, thử giao galloping khi một TID-list ngắn hơn nhiều danh sách kia. Phương pháp này có thể giảm số bước dò cho dữ liệu thưa, nhưng cần chọn điều kiện chuyển đổi từ tỷ lệ độ dài và benchmark thực tế; hai con trỏ vẫn là baseline đơn giản. Ba đề xuất là việc cần đánh giá tiếp, không phải tính năng được báo cáo đã triển khai.

# VI. Ứng dụng

## A. Phân tích giỏ hàng UCI Online Retail

### 1) Chuyển dữ liệu thành giao dịch

Nguồn UCI Online Retail chứa các dòng hóa đơn với mã hóa đơn, mã hàng, mô tả và số lượng [5]. Notebook tải workbook gốc và tái tạo các tệp giao dịch cùng bản đồ tên sản phẩm. Mỗi `InvoiceNo` là một giao dịch. Nhóm loại dòng thiếu trường thiết yếu, hóa đơn có mã bắt đầu bằng `C` và dòng có số lượng không dương; mỗi sản phẩm chỉ giữ một lần trong mỗi hóa đơn, không nhân theo số lượng mua. Mã `StockCode` phân biệt được sắp ổn định rồi ánh xạ thành item nguyên. Sau lọc còn 20.136 hóa đơn và 3.925 mã hàng.

Quy tắc một mã hàng chỉ xuất hiện tối đa một lần trên một hóa đơn làm cho bài toán đo sự hiện diện cùng mua, không đo số lượng hàng. Đây là lựa chọn phù hợp với support nhị phân của Eclat, nhưng có thể bỏ mất tín hiệu về số lượng. Nhóm dùng `minsup=500` hóa đơn và `minconf=0,3`; support bằng ngưỡng được giữ. Eclat tìm 231 itemset phổ biến; bộ sinh luật tạo 78 luật đạt confidence. Mười luật có lift cao nhất được liệt kê ở Bảng II.

| Hạng | Luật rút gọn theo tên mặt hàng | Support | Confidence | Lift |
|---:|---|---:|---:|---:|
| 1 | Pink Regency cup/saucer → Green Regency cup/saucer + Roses Regency cup/saucer | 542 | 0,708 | 18,552 |
| 2 | Green Regency + Roses Regency → Pink Regency | 542 | 0,706 | 18,552 |
| 3 | Pink Regency + Roses Regency → Green Regency | 542 | 0,905 | 17,951 |
| 4 | Green Regency → Pink Regency + Roses Regency | 542 | 0,534 | 17,951 |
| 5 | Pink Regency → Green Regency | 633 | 0,826 | 16,394 |
| 6 | Green Regency → Pink Regency | 633 | 0,624 | 16,394 |
| 7 | Green Regency + Pink Regency → Roses Regency | 542 | 0,856 | 16,174 |
| 8 | Roses Regency → Green Regency + Pink Regency | 542 | 0,508 | 16,174 |
| 9 | Gardeners kneeling pad “Cup of Tea” → Gardeners kneeling pad “Keep Calm” | 546 | 0,720 | 15,886 |
| 10 | Gardeners kneeling pad “Keep Calm” → Gardeners kneeling pad “Cup of Tea” | 546 | 0,598 | 15,886 |

**Bảng II.** Mười luật có lift cao nhất tại `minsup=500`, `minconf=0,3`. Support là số hóa đơn chứa hợp của hai vế. Tên được rút gọn trong bảng; đầu ra đầy đủ ở `results/online_retail_top10_minconf_0.3_minsup_500.txt`.

### 2) Diễn giải và giới hạn

Tám trong mười luật là các hướng khác nhau của ba sản phẩm Regency: Pink, Green và Roses teacup/saucer. Đây không phải tám phát hiện độc lập; nhiều luật được sinh từ cùng một itemset ba sản phẩm. Luật Pink → Green có support 633 và confidence khoảng 0,826: trong những hóa đơn có sản phẩm Pink, phần lớn cũng có Green theo định nghĩa dữ liệu sau lọc. Lift khoảng 16,39 cho biết xác suất đồng xuất hiện ước lượng cao hơn nhiều so với tỷ lệ nền của Green. Các luật Gardeners kneeling pad xuất hiện ở cả hai hướng với lift gần 15,89, một liên hệ đáng xem xét khi bố trí sản phẩm hoặc đề xuất gói hàng.

Không thể từ các luật này khẳng định mua Pink làm khách mua Green, hay ngược lại. Lift cao có thể bị ảnh hưởng bởi sự phổ biến riêng của nhóm sản phẩm, mùa vụ, chiến dịch, khách hàng lặp lại hoặc cách xử lý hóa đơn. Mỗi hóa đơn được tính ngang nhau, còn các đơn lặp lại của cùng khách hàng không được gộp thành cá nhân độc lập. Bảng chỉ mô tả tập dữ liệu và cửa sổ thời gian của nguồn UCI; trước quyết định kinh doanh cần kiểm tra độ ổn định theo thời gian/khách hàng, biên lợi nhuận và thử nghiệm có kiểm soát.

Việc xếp hạng theo lift cũng tạo một dạng thiên lệch trình bày: luật hiếm có thể đạt lift lớn nhưng chỉ bao phủ ít hóa đơn. Ở đây support tối thiểu 500 giúp loại một phần luật quá hiếm, nhưng không thay thế đánh giá quy mô tác động kinh doanh. Vì vậy Bảng II cung cấp đồng thời support, confidence và lift. Ví dụ, confidence 0,905 của Pink+Roses → Green cao hơn confidence 0,826 của Pink → Green, nhưng đó là các tiền đề khác nhau và không nên so như hai dự báo trên cùng một cohort. Confidence có thể cao chỉ vì hệ quả phổ biến; lift chuẩn hóa theo tỷ lệ nền nhưng vẫn phụ thuộc dữ liệu và tiêu chí lọc.

Trong top-10, luật thuận/nghịch và luật có tiền đề hai item làm số dòng nhiều hơn số mẫu sản phẩm độc lập. Cụm Regency xuất hiện lặp lại vì nhiều cách phân hoạch của cùng tập ba item có support cao. Khi trình bày với nhà quản lý, nên gom luật theo itemset chung, báo số hóa đơn hỗ trợ và đánh dấu hướng điều kiện thay vì trình bày mười hàng như mười khám phá riêng. Đây là lý do phần diễn giải nhận diện một cụm tám luật thay vì kể lại từng dòng.

Các bước tiền xử lý ảnh hưởng trực tiếp denominator. Số 20.136 là số hóa đơn sau khi loại cancellation, dòng thiếu trường và số lượng không dương; không phải số dòng workbook. Ngưỡng 500 vì thế tương đương tỷ lệ support tối thiểu xấp xỉ 2,48% trên tập giao dịch sau xử lý. Nếu đưa trả hàng vào, gộp theo khách hàng thay vì invoice hoặc tính số lượng lặp, cả support, confidence và lift đều thay đổi. Người tái lập cần dùng đúng định nghĩa giao dịch ở README và notebook.

## B. Motif k-mer hemoglobin

### 1) Mã hóa chuỗi

Snapshot UniProtKB/Swiss-Prot đã duyệt chứa tám chuỗi hemoglobin của động vật có vú: ba alpha và năm beta, thuộc người, bò, bò yak hoang dã và chuột [6]. Snapshot được cố định trong repo cùng SHA-256 để lần chạy không phụ thuộc dịch vụ mạng. Mỗi protein là một giao dịch; mỗi k-mer liên tiếp gồm amino acid chuẩn là một item. K-mer lặp trong cùng chuỗi chỉ xuất hiện một lần. Bỏ cửa sổ có amino acid mơ hồ; nhóm khai thác alpha và beta độc lập với `k=3`, `minsup=2` và giới hạn itemset tối đa hai item.

Giới hạn độ dài là quyết định riêng cho ứng dụng, không phải thay đổi mặc định của thuật toán. Các chuỗi bảo tồn tạo ra nhiều cặp itemset khi mọi item đơn đã phổ biến; giới hạn này tránh phải xuất toàn bộ tổ hợp dài mà vẫn cho phép xem đồng xuất hiện của hai k-mer. Lần chạy có 448 trimer phân biệt trong toàn snapshot, tạo 6.779 itemset alpha và 15.402 itemset beta (gồm các kích thước không vượt quá hai). Các bảng kết quả chi tiết ghi support tuyệt đối, kích thước nhóm và tỷ lệ support.

| Trimer | Alpha | Beta | Diễn giải trong snapshot |
|---|---:|---:|---|
| `AAW` | 3/3 | 0/5 | Có trong cả ba bản ghi alpha, không thấy trong năm bản ghi beta. |
| `AHG` | 0/3 | 5/5 | Không thấy trong ba bản ghi alpha, có trong cả năm bản ghi beta. |

**Bảng III.** Hai trimer minh họa khác biệt support nhóm. Mẫu số là số chuỗi trong nhóm, không phải số cá thể độc lập hay ước lượng quần thể.

### 2) Ý nghĩa thận trọng

Các trimer trên là tín hiệu mô tả có thể phản ánh khác biệt chuỗi giữa nhóm alpha/beta trong các accession đã chọn. Chúng không chứng minh motif chức năng, cấu trúc gắn ligand hoặc cơ chế sinh học. Các chuỗi của cùng loài/nhóm có thể có quan hệ tương đồng, nên 3/3 và 5/5 không phải cỡ mẫu thống kê độc lập. Tập dữ liệu nhỏ, mất cân bằng, chỉ gồm bốn loài và một tập accession chọn lọc; tỷ lệ support không được khái quát sang toàn bộ động vật có vú.

Mã hóa k-mer cố ý bỏ thông tin vị trí. Hai protein có cùng trimer ở các vị trí hoàn toàn khác nhau vẫn đóng góp cùng item. Điều này phù hợp với bài toán itemset không thứ tự mà Eclat giải, nhưng không mô hình hóa motif liên tục dài hơn, cấu trúc bậc ba hay khoảng cách giữa hai motif. Mỗi k-mer phân biệt chỉ được tính một lần trên một chuỗi; số lần lặp nội chuỗi không làm support tăng. Support phản ánh số accession có mặt, không phải tổng số lần xuất hiện trong mọi chuỗi.

`minsup=2` được áp dụng độc lập cho alpha và beta. Vì kích thước nhóm lần lượt là 3 và 5, support ratio có bước rời rạc 1/3 hoặc 1/5; chênh lệch một accession có thể thay đổi tỷ lệ đáng kể. Hai mẫu 3/3 và 5/5 minh họa lý do phải trình bày cả tử số/mẫu số thay vì chỉ đưa tỷ lệ. `AAW` có 100% trong alpha nhưng không xuất hiện trong beta snapshot; đây không phải tỷ lệ dương tính/âm tính cho toàn bộ loài. Với thiết kế hiện tại không có phép kiểm định thống kê hay hiệu chỉnh họ giả thuyết, và báo cáo không xem kết quả là một biomarker.

Phân tích tiếp theo nên mở rộng accession theo tiêu chí sinh học được xác định trước, giảm thiên lệch lấy mẫu, so sánh theo loài/nhóm có kiểm soát và xác minh motif bằng tài liệu sinh học độc lập. Tăng `k` có thể làm motif đặc hiệu hơn nhưng giảm số lần lặp; giảm `k` làm mẫu phổ biến hơn nhưng kém đặc hiệu. Cần báo cáo giá trị `k`, chính sách ký tự mơ hồ, phiên bản accession và cách chia nhóm để kết quả có thể diễn giải.

# VII. Thảo luận và giới hạn

Kết quả hỗ trợ ba kết luận có phạm vi hẹp. Thứ nhất, bản cài đặt trả cùng itemset và support với SPMF trên 20 cấu hình benchmark đã kiểm tra và vượt bộ test nội bộ. Thứ hai, BitVector có lợi rõ trên hai bộ dữ liệu dày trong phép đo này, nhưng vector phù hợp hơn trên hai bộ thưa. Thứ ba, hai ứng dụng có thể tái tạo từ transaction đã định nghĩa và dùng cùng thuật toán, nhưng diễn giải của chúng bị giới hạn bởi nguồn dữ liệu, ngưỡng và cách biến đổi.

Các thời gian benchmark là số đo một máy cụ thể, một phiên bản Julia và ba lần lặp. SPMF CLI báo thời gian đơn lẻ, còn Julia dùng trung vị ba lần; thời gian khởi động/biên dịch và môi trường JVM khác nhau. Vì vậy đồ thị so sánh SPMF là đối chiếu tham khảo, không phải phép đo kiểm soát hoàn toàn. Báo cáo lưu CSV thô để có thể tính lại thống kê, nhưng không khẳng định khoảng tin cậy từ chỉ ba lần lặp.

## A. Tính hợp lệ nội tại

So sánh hai biểu diễn Julia giữ cùng parser, ngưỡng, thuật toán mở rộng và đầu ra; đó là điểm mạnh cho đối chiếu. Tuy nhiên process mới có chi phí khởi tạo và biên dịch khác với một phiên Julia đã warm-up. Ba lần chạy giúp dùng trung vị giảm ảnh hưởng một lần đo bất thường nhưng chưa đủ để ước lượng phân phối ổn định. Các kết quả runtime trong báo cáo vì vậy được làm tròn và mô tả theo xu hướng; không kiểm định giả thuyết hay tuyên bố khác biệt có ý nghĩa thống kê.

Đối chiếu SPMF chuẩn hóa itemset và support, nhưng SPMF dùng ngưỡng tỷ lệ và runtime Java khác. Phép đổi ngưỡng được chọn để đại diện số đếm tuyệt đối, rồi kiểm tra từng support; nhờ vậy kiểm chứng correctness không phụ thuộc việc hai CLI có cùng kiểu input. Thời gian SPMF là một lần chạy do công cụ báo, có thể bao gồm các overhead khác. Không dùng nó như baseline tốc độ đã được ghép cặp với các lần đo Julia.

RSS là cực đại của tiến trình process mới, có nền memory của Julia và mã benchmark; nó không phải bộ nhớ tăng thêm do Eclat. Kết quả ứng dụng protein giới hạn chiều dài itemset bằng hai, còn benchmark Eclat tổng quát không giới hạn theo mặc định. Do vậy số output của protein không nên so trực tiếp với số output của benchmark hay diễn giải như năng suất khai thác không giới hạn.

## B. Tính khái quát

Bốn benchmark cung cấp độ rộng, số giao dịch và mật độ khác nhau, nhưng không bao phủ mọi loại dữ liệu. Accidents và Chess đại diện hai trường hợp dày; Retail và T10I4D100K đại diện dữ liệu thưa theo bộ nguồn và cấu hình hiện tại. Chỉ một dataset cho scalability và một generator cho width experiment. Vì vậy không thể suy ra ngưỡng density thích ứng áp dụng cho mọi máy, hoặc dự đoán hành vi trên dữ liệu trình tự thời gian/hình ảnh chỉ từ các đồ thị này.

Kết quả Online Retail là snapshot dữ liệu UCI với các filter đã nêu. Kết quả protein chỉ có tám accession; ngay cả khi nhiều k-mer/pair được liệt kê, đơn vị mẫu độc lập vẫn là tám chuỗi. Số itemset lớn không làm tăng cỡ mẫu sinh học. Cần mở rộng dữ liệu và xác định câu hỏi khoa học trước khi chuyển các kết quả từ minh họa sang ứng dụng.

## C. Tính tái lập và phạm vi kết luận

Repo lưu mã nguồn Julia, test, notebook, CSV benchmark/ứng dụng, mã băm của nguồn và lệnh chạy. Dữ liệu benchmark lớn bị loại khỏi Git theo chính sách; lần chạy mới phải tải đúng bản và kiểm tra hash. Dữ liệu protein nhỏ được commit để không cần mạng, còn Online Retail được notebook tải và tiền xử lý lại. Ba luồng này có mức phụ thuộc mạng khác nhau nên báo cáo chỉ xem kết quả tái lập nếu cùng nguồn, phiên bản và quy tắc xử lý.

Test suite đã được chạy từ working tree hiện tại trên Julia 1.12.6 và đạt 73/73 assertion; README ghi lại kết quả này. Repository đã công khai, cấu hình notebook có URL clone và README có liên kết mở notebook từ nhánh `main` trên Colab. Vì một số cập nhật trong working tree chưa được đồng bộ lên GitHub, notebook vẫn cần chạy từ kernel mới sau khi cập nhật mã nguồn; không dựa vào output lưu từ phiên trước mà cần thực thi toàn bộ cell theo đúng thứ tự. Trong Colab không bắt buộc chạy lại toàn bộ benchmark, nhưng notebook phải đọc được CSV đã lưu và tái tạo biểu đồ.

## D. Cách đọc các kết luận

Kết luận chính là conditional: trên những cấu hình cụ thể này, vector TID ít tốn thời gian hơn trên Retail/T10I4D100K, BitVector ít tốn thời gian hơn trên Chess/Accidents; hai biến thể khớp output; output tăng khi `minsup` giảm; tăng giao dịch/độ rộng làm thời gian tăng trong hai thí nghiệm đã thiết kế. Không kết luận rằng Eclat luôn nhanh hơn FP-Growth, BitVector luôn giảm RAM, lift dự báo hành vi cá nhân, hoặc motif nhận diện chức năng protein. Các mệnh đề rộng hơn cần implementation, dữ liệu và thiết kế kiểm định riêng.

RSS đỉnh gồm runtime và chi phí tiến trình; allocated bytes là tổng cấp phát; JVM memory từ SPMF là chỉ số do công cụ báo. Chúng trả lời các câu hỏi khác nhau. Mọi nhận định về bộ nhớ ở đây giữ rõ tên chỉ số thay vì trộn các con số. Các CSV cũng không thay thế phép đo peak RAM toàn hệ thống.

Một số quyết định tiền xử lý ảnh hưởng trực tiếp cách hiểu: Online Retail gom theo hóa đơn và loại hóa đơn hủy, số lượng không dương; protein xem mỗi accession là một giao dịch và mỗi k-mer phân biệt là một item. Thay đổi quy ước sẽ làm thay đổi support và luật. Kết quả do đó gắn với đúng phiên bản dữ liệu, snapshot, ngưỡng và mã hóa đã ghi trong repository.

Mã nguồn benchmark không chứa dữ liệu lớn; bộ dữ liệu tải từ nguồn công khai và được kiểm tra bằng mã băm. Notebook tạo transaction Online Retail, chạy test, hai ứng dụng và biểu đồ từ CSV đã lưu. Nhóm xác nhận đã đọc các tài liệu liên quan và giảng viên đã xác nhận hướng hemoglobin/bộ dữ liệu. Repository đã được công khai tại GitHub và README có liên kết mở notebook trên Colab, nhưng một số cập nhật mới nhất trong working tree cần được đồng bộ lên đó trước khi chạy sạch. Thành viên phải hiểu và có thể giải thích các quyết định thiết kế trong vấn đáp.

# VIII. Kết luận

Báo cáo trình bày Eclat bằng Julia với TID-list dọc, lớp tiền tố và hai cách biểu diễn tidset: vector TID và BitVector. Trên các bộ dữ liệu/ngưỡng đã thử, kết quả khớp SPMF hoàn toàn; hiệu năng phụ thuộc mật độ và đặc điểm từng bộ nên không có biểu diễn thắng phổ quát. Các benchmark đã khảo sát độ đúng, thời gian, số đầu ra, bộ nhớ với phạm vi đo phân biệt, khả năng mở rộng trên Retail và ảnh hưởng độ rộng giao dịch. Hai ứng dụng minh họa luật đồng mua và k-mer protein bằng chính cài đặt của nhóm, đồng thời cho thấy cần tránh diễn giải lift như nhân quả hoặc support trên snapshot nhỏ như kết luận sinh học. Các hướng tiếp theo là biểu diễn tidset thích ứng, giảm cấp phát và thử giao galloping. Những kết luận này chỉ áp dụng trong dữ liệu, cấu hình và giao thức được ghi lại; tái lập rộng hơn cần thêm máy, mẫu và kiểm định.

# Tài liệu tham khảo {#references}

[1] M. J. Zaki, “Scalable Algorithms for Association Mining,” *IEEE Transactions on Knowledge and Data Engineering*, vol. 12, no. 3, pp. 372–390, 2000, doi: [10.1109/69.846291](https://doi.org/10.1109/69.846291).

[2] J. Han, J. Pei, and Y. Yin, “Mining Frequent Patterns without Candidate Generation: A Frequent-Pattern Tree Approach,” *Data Mining and Knowledge Discovery*, vol. 8, pp. 53–87, 2004, doi: [10.1023/B:DAMI.0000005258.31418.83](https://doi.org/10.1023/B:DAMI.0000005258.31418.83).

[3] M. J. Zaki and C.-J. Hsiao, “CHARM: An Efficient Algorithm for Closed Itemset Mining,” in *Proceedings of the 2002 SIAM International Conference on Data Mining*, pp. 457–473, 2002, doi: [10.1137/1.9781611972726.27](https://doi.org/10.1137/1.9781611972726.27).

[4] C. Borgelt, “Frequent Item Set Mining,” *WIREs Data Mining and Knowledge Discovery*, vol. 2, no. 6, pp. 437–456, 2012, doi: [10.1002/widm.1074](https://doi.org/10.1002/widm.1074).

[5] D. Chen, S. Sain, and K. Guo, “Data Mining for the Online Retail Industry: A Case Study of RFM Model-Based Customer Segmentation Using Data Mining,” *Journal of Database Marketing & Customer Strategy Management*, vol. 19, pp. 197–208, 2012, doi: [10.1057/dbm.2012.17](https://doi.org/10.1057/dbm.2012.17). Bộ dữ liệu UCI *Online Retail*, DOI [10.24432/C5BW33](https://doi.org/10.24432/C5BW33), giấy phép CC BY 4.0.

[6] UniProt Consortium, “UniProt: the Universal Protein Knowledgebase in 2023,” *Nucleic Acids Research*, vol. 51, no. D1, pp. D523–D531, 2023, doi: [10.1093/nar/gkac1052](https://doi.org/10.1093/nar/gkac1052). Các accession và endpoint FASTA được liệt kê trong `data/application/hemoglobin/README.md`.

[7] `stephent9`, *Lab1 Frequent Itemset Mining*, Hugging Face Datasets, [https://huggingface.co/datasets/stephent9/Lab1_Frequent_Itemset_Mining](https://huggingface.co/datasets/stephent9/Lab1_Frequent_Itemset_Mining). Thẻ dữ liệu ghi nguồn SPMF/FIMI; tệp benchmark và mã băm được liệt kê trong `data/benchmark/README.md`.
