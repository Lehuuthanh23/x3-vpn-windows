# Hướng dẫn tổ chức kiến trúc Flutter với GetX

Tài liệu này rút ra quy ước từ source hiện tại (`lib/pages`, `lib/routes`, `lib/utils`, `lib/widgets`) để áp dụng cho dự án Flutter khác. Đây là hướng dẫn kiến trúc thực dụng, không yêu cầu sao chép nguyên xi mọi quyết định riêng của ứng dụng.

## 1. Sơ đồ tổng quan

```text
lib/
├── app.dart                 # GetMaterialApp, cấu hình app, dependency toàn cục
├── main.dart                # Khởi tạo Flutter và chạy app
├── routes/
│   ├── app_routes.dart      # Hằng số tên route
│   ├── app_pages.dart       # Ánh xạ route -> View + Binding
│   └── app_navigator.dart   # Hàm điều hướng có tên và truyền dữ liệu
├── pages/                   # Màn hình, nhóm theo tính năng
│   └── feature/
│       ├── feature_view.dart
│       ├── feature_logic.dart
│       ├── feature_binding.dart
│       └── models/           # Model riêng của page, đã map cho UI
├── utils/                   # Helper/mixin dùng lại, không phải UI
├── widgets/                 # Widget dùng chung giữa nhiều tính năng
└── data/                    # Gợi ý bổ sung: API, model và lớp gọi API
    ├── api/                 # Retrofit interfaces + file generated
    ├── controllers/          # Controller gọi API theo nghiệp vụ
    └── models/              # Request/response DTO và file generated
```

Luồng khởi chạy và mở màn hình:

```text
main.dart -> MyApp (GetMaterialApp) -> AppPages -> Page Binding -> Logic -> View
```

## 2. Phân vai `View`, `Logic`, `Binding`

Mỗi màn hình độc lập nên có ba file cùng tên tính năng:

| File | Trách nhiệm |
|---|---|
| `*_view.dart` | Widget tree, layout, gắn sự kiện UI. Đọc state từ Logic và cập nhật phần cần thiết bằng `Obx`/`GetBuilder`. |
| `*_logic.dart` | State và hành vi màn hình: input, validation, gọi controller/service, map kết quả sang page model, điều phối điều hướng. Thường kế thừa `GetxController` hoặc controller phù hợp. |
| `*_binding.dart` | Đăng ký dependency cần cho màn hình. Mặc định dùng `Get.lazyPut` để tạo khi cần; dùng `Get.put` nếu cần tạo ngay hoặc có chủ đích về vòng đời. |
| `models/` | Model thuộc riêng page, biểu diễn dữ liệu đã chuẩn hóa để UI sử dụng; không nhất thiết trùng cấu trúc response API. |

Ví dụ tối giản:

```dart
// profile_binding.dart
class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileLogic>(() => ProfileLogic());
  }
}

// profile_logic.dart
class ProfileLogic extends GetxController {
  final isSaving = false.obs;

  Future<void> save() async {
    isSaving.value = true;
    try {
      // Gọi service/repository và xử lý kết quả.
    } finally {
      isSaving.value = false;
    }
  }
}

// profile_view.dart
class ProfileView extends GetView<ProfileLogic> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) => Obx(
        () => FilledButton(
          onPressed: controller.isSaving.value ? null : controller.save,
          child: Text(controller.isSaving.value ? 'Đang lưu' : 'Lưu'),
        ),
      );
}
```

Trong source hiện tại, một số View tự gọi `Get.find<Logic>()` thay vì dùng `GetView`; cả hai cách đều hợp lệ. Chọn một quy ước nhất quán cho repo. Logic nên dispose `TextEditingController`, `FocusNode`, subscription/stream do nó tạo trong `onClose()`; khởi tạo và gắn listener thường làm ở `onInit()`/`onReady()`.

### State phản ứng

- Dùng `.obs` cho giá trị UI cần quan sát; bọc đúng vùng UI phụ thuộc bằng `Obx`.
- Với controller dùng `GetBuilder`, gọi `update()` sau khi đổi state.
- Không bọc toàn màn hình bằng `Obx` nếu chỉ một vài thành phần đổi; giữ vùng rebuild nhỏ.
- Không biến mọi biến thành observable. State nội bộ không ảnh hưởng UI nên là field thường.
- Với form, Logic giữ controller/focus node và quy tắc validation; View dựng trường nhập và gọi hành động tương ứng.

## 3. Tổ chức `pages/`

Nhóm theo tính năng/nghiệp vụ, không gom mọi màn hình vào một thư mục phẳng:

```text
pages/
├── auth/
│   ├── login/{login_view,login_logic,login_binding}.dart
│   ├── register/{register_view,register_logic,register_binding}.dart
│   └── widget/                 # Widget chỉ phục vụ auth
├── contacts/
│   ├── contacts_view.dart      # Tính năng gốc có thể ít file
│   ├── contacts_logic.dart
│   ├── contacts_binding.dart
│   ├── models/                  # Model/list item dành riêng cho page contacts
│   └── add_by_search/          # Màn hình con
└── home/{home_view,home_logic,home_binding}.dart
```

Quy ước rút ra từ app:

1. Tên thư mục/file theo tính năng, ưu tiên `snake_case` và tên có ý nghĩa.
2. Tính năng nhỏ có thể đặt trực tiếp trong `pages/feature`; tính năng nhiều màn hình thì tạo thư mục con theo nhóm.
3. Widget chỉ dùng trong một tính năng đặt trong `pages/<feature>/widget(s)/`; widget thực sự dùng chung mới đưa ra `lib/widgets/`.
4. Khi thêm màn hình, tạo View/Logic/Binding (trừ màn hình tĩnh hoặc rất đơn giản có lý do rõ ràng), rồi đăng ký route.
5. Hạn chế để View gọi API, tự quản lý nghiệp vụ, hoặc chứa state phức tạp. Tách sang Logic/service để màn hình dễ đọc và tái sử dụng.
6. Nếu response cần chuyển đổi trước khi hiển thị, khai báo model dành riêng cho page trong `pages/<feature>/models/` (hoặc `models/` cạnh Logic của page nhỏ). Logic/controller chuyển DTO sang page model; View chỉ đọc page model.

## 4. Điều hướng trong `routes/`

### `app_routes.dart`: nguồn tên route duy nhất

Khai báo đường dẫn bằng hằng số để tránh chuỗi rải rác:

```dart
abstract class AppRoutes {
  static const profile = '/profile';
  static const editProfile = '/edit_profile';
}
```

### `app_pages.dart`: route registry

Mỗi route ghép tên, hàm tạo View và Binding. Source hiện tại dùng helper `_pageBuilder` để áp dụng transition/pop gesture mặc định; dự án mới có thể dùng `GetPage` trực tiếp nếu chưa cần helper.

```dart
GetPage(
  name: AppRoutes.profile,
  page: () => const ProfileView(),
  binding: ProfileBinding(),
)
```

### `app_navigator.dart`: API điều hướng cho tính năng

Đặt các hàm điều hướng có tên ở một facade duy nhất. Hàm này dùng route constant và quy định dữ liệu/kiểu chuyển trang:

```dart
class AppNavigator {
  AppNavigator._();

  static Future<T?>? openProfile<T>({required String userId}) =>
      Get.toNamed<T>(AppRoutes.profile, arguments: {'userId': userId});
}
```

Ý nghĩa thường dùng:

- `Get.toNamed`: mở trang mới, giữ trang trước trong stack.
- `Get.offAndToNamed`: thay trang hiện tại, thường dùng sau đăng nhập/đăng xuất.
- `Get.offAllNamed`: xóa stack và mở luồng mới, ví dụ quay về gốc sau khi kết thúc phiên.
- `Get.back(result: value)`: đóng trang và trả kết quả nếu caller cần.

Ưu tiên gọi `AppNavigator` từ Logic/View để tập trung quy ước. `Get.back()` vẫn phù hợp cho thao tác đóng dialog hoặc pop đơn giản. Khi truyền dữ liệu, thống nhất cách nhận (`Get.arguments` hoặc parameters), đặt key rõ ràng, kiểm tra null/kiểu dữ liệu ở điểm nhận; tránh phụ thuộc vào ép kiểu không kiểm tra. Với route có nhiều dữ liệu, cân nhắc tạo class arguments thay cho map.

Checklist thêm một route:

1. Thêm hằng số trong `app_routes.dart`.
2. Tạo View/Logic/Binding phù hợp.
3. Thêm `GetPage` trong `app_pages.dart`.
4. Thêm hàm mở trang trong `app_navigator.dart` nếu màn hình được mở từ nơi khác.
5. Dùng route constant thay vì viết path dạng chuỗi tại nơi gọi.

## 5. Vòng đời dependency GetX

Source hiện tại phân dependency thành hai phạm vi:

- `InitBinding` được gắn vào `GetMaterialApp.initialBinding` để đăng ký controller dùng xuyên app bằng `Get.put`.
- Binding của từng route đăng ký Logic riêng cho màn hình, thường bằng `Get.lazyPut`.

Áp dụng theo nguyên tắc:

- Đăng ký toàn cục chỉ cho dependency thực sự dùng ở nhiều luồng hoặc cần tồn tại suốt app.
- Đăng ký theo route cho state thuộc riêng màn hình để vòng đời không bị kéo dài ngoài ý muốn.
- Tránh đăng ký cùng một lớp ở nhiều binding nếu không kiểm soát rõ `tag`/vòng đời.
- Dùng `Get.find<T>()` để lấy dependency đã đăng ký; bảo đảm Binding chạy trước khi View/Logic cần nó.
- Chỉ dùng `tag`, `fenix`, `permanent` khi có nhu cầu vòng đời cụ thể và được ghi nhận rõ.

## 6. API, Retrofit và model JSON

Đây là phần nên bổ sung khi áp dụng kiến trúc sang dự án cần REST API. Source repo hiện tại có `dio` và `build_runner`, nhưng `pubspec.yaml` chưa khai báo `retrofit`, `retrofit_generator`, `json_annotation` hoặc `json_serializable`; vì vậy cấu trúc dưới đây là đề xuất cho dự án mới, không phải mô tả phần đã được thiết lập trong app.

### Cấu trúc thư mục đề xuất

```text
lib/
└── data/
    ├── api/
    │   ├── api_client.dart
    │   ├── auth_api.dart
    │   └── auth_api.g.dart          # Sinh tự động, không sửa tay
    ├── controllers/
    │   └── auth_api_controller.dart # Lớp được Binding cung cấp cho Logic
    └── models/
        ├── request/
        │   └── login_request.dart
        └── response/
            └── login_response.dart
```

Ở đây, `controllers/` là lớp gọi API theo nghiệp vụ mà bạn yêu cầu. Nó nhận Retrofit client, gọi endpoint và có thể chuẩn hóa kết quả/lỗi. `Logic` của từng màn hình gọi lớp này và quản lý state UI; `View` chỉ hiển thị state. Không đặt HTTP trực tiếp trong View. Nếu ứng dụng lớn lên, có thể đổi tên lớp này thành `repository` hoặc chèn thêm repository để tách hẳn state GetX khỏi data layer.

### Khai báo dependency và sinh code

Trong dự án sử dụng Retrofit với Dio, khai báo các package runtime và generator tương ứng trong `pubspec.yaml` (chọn phiên bản tương thích với Flutter/Dart của dự án):

```yaml
dependencies:
  dio: <compatible-version>
  retrofit: <compatible-version>
  json_annotation: <compatible-version>

dev_dependencies:
  build_runner: <compatible-version>
  retrofit_generator: <compatible-version>
  json_serializable: <compatible-version>
```

Chạy generator sau khi tạo/sửa API hoặc model:

```bash
dart run build_runner build --delete-conflicting-outputs
```

File `*.g.dart` là output tự sinh, được commit theo quy ước repo nếu dự án yêu cầu, và không chỉnh sửa thủ công. Khi generator báo conflict, kiểm tra file nguồn/phiên bản package rồi chạy lại lệnh trên.

### Retrofit API interface

```dart
// lib/data/api/auth_api.dart
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/request/login_request.dart';
import '../models/response/login_response.dart';

part 'auth_api.g.dart';

@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String? baseUrl}) = _AuthApi;

  @POST('/auth/login')
  Future<LoginResponse> login(@Body() LoginRequest request);
}
```

Tạo một `Dio` dùng chung để cấu hình `baseUrl`, timeout, interceptor token/logging và xử lý lỗi; truyền instance đó vào các API client. Không tạo Dio mới cho từng request. Giữ endpoint và kiểu HTTP trong interface Retrofit.

### Request/response model bằng `json_annotation`

Mỗi DTO khai báo `part` tương ứng và dùng `@JsonSerializable`; các tên JSON khác Dart được ánh xạ bằng `@JsonKey(name: ...)`:

```dart
// lib/data/models/request/login_request.dart
import 'package:json_annotation/json_annotation.dart';

part 'login_request.g.dart';

@JsonSerializable()
class LoginRequest {
  const LoginRequest({required this.phone, required this.password});

  final String phone;
  final String password;

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}
```

```dart
// lib/data/models/response/login_response.dart
import 'package:json_annotation/json_annotation.dart';

part 'login_response.g.dart';

@JsonSerializable()
class LoginResponse {
  const LoginResponse({required this.accessToken});

  @JsonKey(name: 'access_token')
  final String accessToken;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);
}
```

Model cần phản ánh schema API: kiểu dữ liệu, field tùy chọn/nullability, key JSON, nested object/list và default value. Tách `request/` với `response/` để tránh dùng nhầm một DTO cho hai chiều hoặc cho nhiều endpoint có schema khác nhau. Với model lồng nhau, mỗi lớp cũng khai báo `@JsonSerializable()` và `part` riêng; cấu hình `explicitToJson` khi cần serialize nested object rõ ràng.

### Model của page và bước mapping

Phân biệt model API với model page:

- **API DTO** trong `data/models/request|response/` phản ánh chính xác JSON gửi/nhận và thường dùng `json_annotation` để serialize.
- **Page model** trong `pages/<feature>/models/` phản ánh nhu cầu hiển thị của một màn hình/feature. Có thể gộp, đổi tên, định dạng hoặc tính thêm field từ DTO; thường không cần annotation JSON vì không serialize trực tiếp.
- Không để View phụ thuộc vào response DTO nếu UI cần cấu trúc khác. Mapping đặt trong Logic hoặc mapper riêng của feature để chuyển đổi rõ ràng.

Ví dụ:

```dart
// pages/contacts/models/contact_item_model.dart
class ContactItemModel {
  const ContactItemModel({
    required this.id,
    required this.displayName,
    required this.initial,
  });

  final String id;
  final String displayName;
  final String initial;
}
```

```dart
// contacts_logic.dart (rút gọn)
final contacts = <ContactItemModel>[].obs;

Future<void> loadContacts() async {
  final response = await contactsApiController.getContacts();
  contacts.assignAll(response.items.map((item) => ContactItemModel(
        id: item.userId,
        displayName: item.nickname.isNotEmpty ? item.nickname : item.userId,
        initial: makeInitial(item.nickname),
      )));
}
```

Luồng dữ liệu khi có mapping:

```text
API JSON <-> API Request/Response DTO <-> Retrofit API
                                      -> API Controller -> Logic/Mapper
                                                       -> Page Model -> View
```

Nếu nhiều page dùng cùng một mô hình nghiệp vụ đã chuẩn hóa, cân nhắc chuyển model đó sang lớp/domain dùng chung thay vì để một page sở hữu rồi import chéo.

### Lớp gọi API và GetX Binding

```dart
// lib/data/controllers/auth_api_controller.dart
class AuthApiController {
  AuthApiController(this._api);

  final AuthApi _api;

  Future<LoginResponse> login(LoginRequest request) => _api.login(request);
}
```

Đăng ký `Dio`/API client và controller ở dependency scope phù hợp. Ví dụ API client là singleton theo app, còn controller này có thể dùng toàn app:

```dart
class ApiBinding extends Bindings {
  @override
  void dependencies() {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
    Get.put<AuthApi>(AuthApi(dio), permanent: true);
    Get.put<AuthApiController>(AuthApiController(Get.find<AuthApi>()));
  }
}
```

Trong app thật, đưa cấu hình Dio/base URL ra khỏi Binding để dễ đổi môi trường; không hard-code địa chỉ API trong controller. `Logic` của màn hình có thể `Get.find<AuthApiController>()`, gọi hàm nghiệp vụ và cập nhật `.obs` cho trạng thái loading/data/error. Dùng kiểu trả về/exception thống nhất để màn hình xử lý lỗi có chủ đích.

## 7. Quy tắc cho `utils/`

`utils/` phù hợp với logic dùng lại có phạm vi nhỏ, độc lập với layout và ít phụ thuộc vào một màn hình, ví dụ formatter, helper chuyển đổi dữ liệu, hoặc mixin kiểm tra cập nhật. File hiện tại gồm `character_length_limiting_formatter.dart` và `upgrade_manager.dart`.

- Mỗi file nên tập trung một nhiệm vụ; đặt tên theo hành vi/khái niệm.
- Không biến `utils` thành nơi chứa mọi nghiệp vụ. Logic cần dữ liệu/domain dependency nên nằm trong service/repository hoặc controller phù hợp.
- Hàm tiện ích thuần nên nhận input và trả output, tránh đọc global state hoặc điều hướng ngầm.
- Mixin như `UpgradeManger` (tên trong source hiện tại) có thể giữ hành vi dùng chung, nhưng cần cân nhắc rõ object nào sở hữu state và gọi nó ở thời điểm nào.
- Nếu một nhóm helper lớn dần hoặc có vòng đời/dependency riêng, tách thành lớp service có trách nhiệm rõ ràng.

## 8. Quy tắc cho `widgets/`

`lib/widgets/` chứa UI dùng lại ở nhiều tính năng: trong repo có các component menu, item liên hệ, button, switch, picker và `AppView`. Component chỉ dùng ở một tính năng nên ở trong thư mục tính năng để tránh làm thư viện chung phình to.

- Widget nên nhận dữ liệu/callback qua constructor, không tự tìm controller nghiệp vụ bất kỳ nếu không phải component cấp ứng dụng.
- Tách widget khi có thể đặt tên cho một phần UI, phần đó có thể tái dùng, hoặc giúp View dễ đọc hơn.
- Giữ component chung ít phụ thuộc vào route/tính năng cụ thể.
- Đặt các nhóm component lớn trong thư mục con (ví dụ `widgets/tools/`).
- Dùng tên thể hiện vai trò (`ProfileCard`, `MenuItemWithValue`) và API constructor nhất quán.

## 9. Khởi tạo app

`main.dart` nên giữ ngắn: khởi tạo binding Flutter, cấu hình nền tảng cần thiết rồi chạy widget gốc. `app.dart` cấu hình `GetMaterialApp`, route list, initial route, initial binding, locale/theme và các observer cấp ứng dụng. Cấu hình hỗ trợ toàn app có thể được bọc trong widget như `AppView`, nhưng không đưa nghiệp vụ của một tính năng vào đây.

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
        initialRoute: AppRoutes.splash,
        getPages: AppPages.routes,
        initialBinding: AppBinding(),
      );
}
```

## 10. Quy trình thêm tính năng mới

1. Xác định feature và các màn hình con; tạo cây thư mục dưới `pages/`.
2. Tạo `*_view.dart`, `*_logic.dart`, `*_binding.dart` cho mỗi màn hình có state/hành vi.
3. Đăng ký state màn hình trong Binding; chỉ đưa dependency lên Binding toàn cục khi cần dùng xuyên app.
4. Khai báo route constant, route page và Binding tương ứng.
5. Bổ sung hàm vào `AppNavigator` nếu màn hình được mở từ nơi khác.
6. Đặt widget chỉ thuộc feature cạnh feature; chỉ đưa component dùng chung vào `widgets/`.
7. Đặt helper thuần/dùng chung vào `utils/`; nghiệp vụ có dependency nên đặt ở lớp chuyên trách.
8. Rà soát lifecycle: dispose controller/focus/subscription do Logic sở hữu và kiểm tra dữ liệu route đầu vào.
9. Nếu feature gọi API: xác định request/response theo schema endpoint, tạo Retrofit method và DTO `json_annotation`, generate `*.g.dart`, rồi đăng ký lớp gọi API qua Binding.
10. Tạo page model nếu dữ liệu API cần chuẩn hóa cho UI; map response DTO sang page model trong Logic/mapper và để View chỉ phụ thuộc vào model phù hợp với màn hình.

## 11. Lưu ý khi áp dụng sang repo khác

- Giữ nguyên tắc phân vai và luồng route; đổi tên thư mục/class theo domain dự án.
- Không cần tạo đủ ba file cho màn hình chỉ hiển thị tĩnh; tránh boilerplate không mang lại ích lợi.
- App hiện tại có một số quy ước lịch sử chưa đồng nhất (chẳng hạn `widget`/`widgets`, cách viết hoa tên thư mục, một số route gọi `Get` trực tiếp). Khi bắt đầu repo mới, nên chọn casing và cách gọi thống nhất ngay từ đầu.
- `pages/` là tổ chức theo feature. Nếu dự án lớn, có thể mở rộng thành `features/` và tách `data/domain/presentation`; phần điều hướng GetX và nguyên tắc Binding vẫn áp dụng được.
