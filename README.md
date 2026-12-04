# ClownEdit 1.0.4 — Dò v2 + Bảng trong app + Sửa Messenger thử nghiệm (công tắc riêng, mặc định tắt)

ClownEdit là tweak riêng của anh (gói `com.anhdang.clownedit`), tách từ phần
Anonymous / "chú hề" của ZUS: sửa nội dung tin nhắn **chỉ trên máy mình** để
quay màn hình troll — người kia vẫn thấy tin gốc, máy chủ không đổi gì.

## 1.0.4 thay đổi gì so với 1.0.3

Anh test 1.0.3 trên máy (2026-12-05): **Messenger hết văng** (khối sửa 1
đạt), nhưng **vẫn không có log nào, Trạng thái module vẫn ghi "chưa từng
nạp"** dù đã bật công tắc và mở app. Kết luận rút ra: module CÓ chạy trong
app (hết văng đúng theo thay đổi code là bằng chứng), nhưng **mọi kênh ghi
từ trong app ra ngoài đều bị chặn từ phía app** — ghi CFPreferences bị
cfprefsd chặn vì domain không thuộc app, ghi file trực tiếp ra thư mục
Preferences và `/var/tmp` cũng không qua được sandbox của app Meta. Trang
Cài đặt đọc đúng hết, chỉ là không có gì để đọc.

1.0.4 đổi hẳn đường chẩn đoán sang **bảng TRONG APP kiểu ZUS**:

- Mỗi app đích khi nạp sẽ hiện **nút tròn ClownEdit** nổi ở cạnh phải màn
  hình (ẩn được ngay trong bảng, ẩn là ẩn hết phiên đó).
- Bấm nút tròn mở **bảng trong app**: phiên bản tweak, phiên bản app, **giá
  trị công tắc module đọc được lúc nạp** (kiểm chứng luôn chiều đọc), trạng
  thái từng kênh ghi (file Preferences / `/var/tmp` / Documents của app:
  OK hay THẤT BẠI — từ 1.0.4 log ghi vào **cả ba đường** và ghi nhận từng
  đường), và **log RAM** module giữ ngay trong tiến trình (kênh chắc chắn).
- Trong bảng có **Dò ngay** (quét tại chỗ, xem kết quả ngay trong bảng) và
  **Xuất log** — ghi file vào thư mục tạm của app rồi mở bảng chia sẻ của
  chính app, đúng kênh ZUS dùng để gửi log ra ngoài.
- Phần dò và module sửa Messenger giữ nguyên như 1.0.3.

## 1.0.3 thay đổi gì so với 1.0.2

Anh test 1.0.2 trên máy (2026-12-05): **vẫn không tạo được log, Messenger vẫn
văng khi đang dùng**. Rà lại toàn bộ code thì thấy 2 lỗi thật, 1.0.3 sửa cả hai:

1. **Văng Messenger — lỗi trong 2 hook UILabel của module sửa.** Hai hook
   `setText:` / `setAttributedText:` không có cổng kiểm tra luồng chính: chúng
   chạy trên MỌI lần cấp chữ (kể cả từ luồng nền, mà giao diện Meta cấp chữ từ
   luồng nền rất nhiều) rồi leo cây superview, đọc cửa sổ, **gắn cử chỉ ấn giữ
   và bật tương tác** ngay trên đường nóng — thao tác UIKit ngoài luồng chính
   là hành vi không xác định. Tính chất sập cũng đổi khớp: 1.0.0 sập đúng mốc
   ~20 giây (nhịp quét), 1.0.2 sập "khi đang dùng" (đúng phần mới này).
   → 1.0.3: hai hook **chỉ thay chữ, chỉ trên luồng chính**, ngoài luồng chính
   cho qua nguyên vẹn; việc gắn cử chỉ chuyển sang hook `didMoveToWindow` của
   cell (luồng chính, một lần mỗi nhãn, lúc cell vào cửa sổ); và module sửa có
   **công tắc riêng `edit_messenger` MẶC ĐỊNH TẮT** — phần dò chạy độc lập,
   nếu Messenger lại văng thì tắt công tắc này là cô lập được ngay thủ phạm.
2. **Không tạo được log — kênh file chết ở app Meta.** Cả hai đường ghi file
   trực tiếp (thư mục Preferences và `/var/tmp`) đều không về được từ
   Messenger: Zalo cho ghi không có nghĩa là Meta cho ghi. Khi cả hai bị chặn,
   log rơi vào tmp riêng của app — nút Xuất trong Cài đặt không bao giờ đọc tới.
   → 1.0.3: **log chính lưu ngay trong vùng cài đặt dùng chung** (khoá
   `log_<app>`, tối đa 300 dòng/app, đi qua cfprefsd — cùng cơ chế với công tắc
   và heartbeat mà Cài đặt đọc được chắc chắn). Xem log / Xuất log đọc kênh này
   trước; file chỉ còn là kênh phụ. Xoá log dọn cả hai kênh.

Giữ nguyên từ 1.0.2: dò v2 không tự quét (chỉ quét khi bấm **Dò ngay** lúc app
đang mở), vòng quét đã kẹp bộ nhớ an toàn, heartbeat + trang **Trạng thái module**.

## Cách sửa tin trong Messenger (bản thử nghiệm)

0. Vào **Cài đặt → ClownEdit** bật công tắc **"Bật module sửa Messenger"**
   (mặc định tắt), rồi **mở lại hẳn Messenger**.
1. Mở Messenger, vào một đoạn chat bất kỳ.
2. **Ấn giữ ~0.55 giây lên bong bóng chữ** (tin của mình hay của người ta đều
   được) → bảng sửa hiện ra, có mục **Bản gốc** (chỉ đọc) và ô **Nội dung hiển thị**.
3. Gõ nội dung mới → **Lưu**. Bong bóng đổi chữ ngay; cuộn đi cuộn lại vẫn giữ;
   thoát Messenger mở lại vẫn giữ (bản sửa lưu trên máy).
4. Muốn trả về gốc: ấn giữ lại bong bóng đó → **Khôi phục gốc**.
5. Muốn dọn sạch: **Cài đặt → ClownEdit → Xoá mọi bản sửa** → mở lại Messenger.

Giới hạn nói thẳng của bản này:

- Chỉ sửa **bong bóng chữ dạng nhãn (UILabel)** trong Messenger. Bong bóng nào
  Messenger vẽ bằng cơ chế khác (không phải UILabel) thì ấn giữ không mở được
  bảng sửa ở bản này — gửi log về, em làm tiếp theo đúng dữ liệu đó.
- Bản sửa gắn theo **đúng nội dung chữ gốc**: hai tin trùng nội dung y hệt nhau
  trong Messenger sẽ cùng hiện nội dung đã sửa.
- Chỉ sửa chữ — ảnh, sticker, tin thoại không sửa.

## Cách dò các app (cả 7 app, từ 1.0.4)

1. Mở app cần dò — sẽ thấy **nút tròn ClownEdit** nổi ở cạnh phải màn hình.
   (Không thấy nút tròn = module chưa vào được app đó, báo lại ngay.)
2. Vào màn hình chat / bình luận cần xem cấu trúc, bấm nút tròn mở bảng.
3. Bấm **Dò ngay** trong bảng, chờ vài giây — kết quả quét hiện ngay trong
   ô log của bảng.
4. Bấm **Xuất log** trong bảng, gửi file cho em qua bảng chia sẻ.

Lưu ý: mã Tin nhắn (iMessage) `com.apple.MobileSMS` vẫn là **mã ứng viên**,
chưa xác nhận bằng Filza trên máy anh — nếu iMessage không hiện nút tròn
thì kiểm tra lại mã này trước. Trang Trạng thái module trong Cài đặt có thể
vẫn ghi "chưa từng nạp" do kênh cài đặt bị chặn từ phía app — bảng trong
app mới là nguồn xem chính.

## Ghi log an toàn

Log **không chứa nội dung tin nhắn**: chỉ có tên class, tên hàm, độ dài ký tự
và số đếm. Bản sửa Messenger lưu trong vùng cài đặt của ClownEdit trên máy
(`edits_messenger`), không gửi đi đâu.
