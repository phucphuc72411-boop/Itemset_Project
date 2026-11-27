# Dữ liệu chuẩn (benchmark)

Kho lưu trữ nguồn: [stephent9/Lab1_Frequent_Itemset_Mining](https://huggingface.co/datasets/stephent9/Lab1_Frequent_Itemset_Mining). Thẻ dữ liệu ghi giấy phép MIT và cho biết các tệp benchmark được lấy từ SPMF Data Mining Library và FIMI Repository. Các tệp được lưu cục bộ để chạy thực nghiệm nhưng bị loại khỏi Git theo `.gitignore`; khi clone repo mới, tải lại từ URL nguồn.

Bộ đọc dữ liệu đã xác minh số giao dịch và thống kê sau:

| File | Transactions | Distinct items | Average width | SHA-256 |
|---|---:|---:|---:|---|
| `retail.txt` | 88,162 | 16,470 | 10.306 | `732C26DE19888CB570D3FBB97E47206A9B1C0CE064F85DC1403314BA38F04EAA` |
| `chess.txt` | 3,196 | 75 | 37.000 | `A12EA887DF58A396709430AF5BF0A9A32D1F6EBA8E7C13DD41F28B98572C5DB2` |
| `accidents.txt` | 340,183 | 468 | 33.808 | `8C2275550966E3CB4B6066F2BB168489A9566C500AF559FA3925F1B11D97F0CD` |
| `T10I4D100K.txt` | 100,000 | 870 | 10.102 | `949983F61AA976D1B774474FADD31C5F15775B24728A5E7C8B79801822AB3F89` |
| `mushroom.txt` | 8,416 | 119 | 23.000 | `3BC1159B06BAA231932810D1D58CBB958684BE88B6DAA8E3672F8D76C5F0EB98` |

**Sai khác của Mushroom:** `itemset.md` ghi 8.124 giao dịch, nhưng bản mirror SPMF/FIMI này có 8.416 giao dịch. Không gộp kết quả của bản này với biến thể 8.124 giao dịch. Kế hoạch hiện tại dùng bốn bộ dữ liệu có số giao dịch khớp yêu cầu; Mushroom chỉ được giữ cục bộ để kiểm tra thêm.

Tiền xử lý: không có bước nào ngoài bộ đọc dữ liệu của dự án, vốn bỏ dòng trắng; thuật toán loại item trùng trong cùng một giao dịch. Giao dịch gốc và thứ tự của chúng được giữ nguyên; các giao dịch trùng vẫn được tính riêng. Các tệp benchmark gốc bị Git bỏ qua và không được commit.
