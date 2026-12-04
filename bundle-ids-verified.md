# ClownEdit — Bundle ID đã kiểm chứng từ iTunes Lookup

Kiểm chứng ngày 2026-12-04 ~18:37 giờ VN (crawl 11:35–11:38 UTC), theo đúng bài học
AGENTS.md #27: tra `https://itunes.apple.com/lookup?id=<trackId>`, không ghi theo trí nhớ.
(Zalo từng chết cả 3 bản vì filter ghi nhầm `com.vng.zalo` của macOS.)

## Bảng bundle ID (dùng cho filter của tweak)

| App | trackId | bundleId (iOS, đã kiểm chứng) | Bản hiện tại | Ngày phát hành bản đó | iOS tối thiểu |
|---|---|---|---|---|---|
| Messenger | 454638411 | `com.facebook.Messenger` | 589.0.0 | 2026-12-01 | 15.1 |
| WhatsApp | 310633997 | `net.whatsapp.WhatsApp` | 26.47.73 | 2026-12-01 | 15.5 |
| Telegram | 686449807 | `ph.telegra.Telegraph` | 13.5 | 2026-12-01 | 15.0 |
| Instagram | 389801252 | `com.burbn.instagram` | 457.1 | 2026-12-03 | 16.3 |
| Facebook | 284882215 | `com.facebook.Facebook` | 589.0.0 | 2026-12-02 | 15.1 |
| TikTok | 835599320 | `com.zhiliaoapp.musically` | 48.0.0 | 2026-11-30 | 15.0 |

## iMessage — chưa kiểm chứng được qua Lookup

iMessage là app gốc của Apple, không có trên App Store nên Lookup không trả về.
Bundle ID theo chuẩn app gốc là `com.apple.MobileSMS` — nhưng PHẢI xác nhận lại trên
máy anh bằng Filza (⭐ → Applications → dòng xám dưới tên Tin nhắn) trước khi ghi filter,
đúng quy trình đã dùng cho VersionGate.

## Lưu ý cho bản dò 1.0.0

- Instagram yêu cầu iOS tối thiểu 16.3 — máy anh 16.3.1 vừa đủ, không còn dư địa;
  nếu Instagram cập nhật lên sàn cao hơn thì module DM có thể rớt, log dò sẽ cho biết.
- Cả 6 app đều vừa phát hành bản mới trong tuần 30/11–03/12 — bản dò nên ghi rõ
  version app vào log (như thiết kế đã chốt) để đối chiếu khi app cập nhật.
- Thứ tự dò đã chốt với anh: Messenger → WhatsApp → iMessage → Instagram → Telegram.
- Facebook / TikTok chỉ thêm vào nếu anh chốt ở câu hỏi đang chờ (widget 2026-12-04 18:06);
  bundle ID đã tra sẵn ở bảng trên, không cần tra lại.
- Package prefix cho dự án mới: `com.anhdang.*` (quy tắc 2026-11-20).
