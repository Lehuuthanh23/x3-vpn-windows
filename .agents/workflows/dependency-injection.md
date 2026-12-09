# Binding và dependency

- Hạ tầng được initialize trong ServiceLocator; controller toàn app hiện ở AppBinding.
- Module dùng XxxBinding với Get.lazyPut hoặc kiểu registration đang phù hợp; inject data controller qua constructor như IpCheckLogic.
- HomeBinding cấp dependency cho các tab không đi qua GetPage riêng. Cần kiểm tra thêm Binding của named route khi feature có hai đường mở.
- VpnBinding đăng ký VpnLogic permanent đúng một instance với isRegistered guard. Giữ tunnel khi tab/auth route thay đổi.
- Không gọi Get.put trong build hoặc thêm permanent/fenix cho mọi module theo mặc định.
- Xác định ai gọi onClose/dispose, ai sở hữu stream/timer và ai reset state khi logout. Test không để Get registry lọt sang case tiếp theo.
