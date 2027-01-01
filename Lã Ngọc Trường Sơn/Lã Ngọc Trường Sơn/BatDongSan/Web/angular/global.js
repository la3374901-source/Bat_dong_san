// Gọi qua gateway; gateway chuyển tiếp sang API
var current_url = "http://localhost:5000";

/* Module dùng chung: đăng nhập, gắn token, báo lỗi, định dạng, header/footer, phân trang, tệp */
var chung = angular.module('Chung', []);

chung.factory('Auth', function () {
    function layUser() {
        var user = JSON.parse(localStorage.getItem('user'));
        // hetHanLuc là giờ UTC do API trả về
        return user && new Date(user.hetHanLuc) > new Date() ? user : null;
    }
    function vaiTro() { return (layUser() || {}).vaiTro; }
    function trangChu() {
        return vaiTro() === 'QUAN_TRI' || vaiTro() === 'MOI_GIOI' ? 'index.html' : 'timtin.html';
    }
    return {
        user: layUser,
        vaiTro: vaiTro,
        trangChu: trangChu,
        laAdmin: function () { return vaiTro() === 'QUAN_TRI'; },
        laMoiGioi: function () { return vaiTro() === 'MOI_GIOI'; },
        laKhach: function () { return vaiTro() === 'KHACH_HANG'; },
        dangXuat: function () {
            localStorage.removeItem('user');
            window.location.href = 'dangnhap.html';
        },
        // Gọi đầu mỗi controller. choPhep: danh sách vai trò được vào trang (bỏ trống là mọi vai trò).
        batBuocDangNhap: function (choPhep) {
            var user = layUser();
            if (!user) {
                window.location.href = 'dangnhap.html';
                return null;
            }
            if (choPhep && choPhep.indexOf(user.vaiTro) < 0) {
                window.location.href = trangChu();
                return null;
            }
            return user;
        }
    };
});

chung.config(function ($httpProvider, $qProvider) {
    // Lỗi HTTP đã được interceptor bên dưới hiển thị
    $qProvider.errorOnUnhandledRejections(false);

    $httpProvider.interceptors.push(function ($q) {
        function baoLoi(res) {
            var data = res.data;
            if (res.status === 401 && res.config.url.indexOf('dang-nhap') < 0) {
                localStorage.removeItem('user');
                window.location.href = 'dangnhap.html';
            } else if (res.config.imLang) {
                // Trang tự xử lý lỗi này
            } else if (res.status <= 0) {
                alert('Không kết nối được API tại ' + current_url + '. Hãy chạy project API trước.');
            } else if (!(data && data.danhSachLoi)) {
                // Lỗi CSV (danhSachLoi) do trang tự hiển thị
                alert((data && data.detail) || 'Có lỗi xảy ra (mã ' + res.status + ').');
            }
            return $q.reject(res);
        }
        return {
            request: function (config) {
                var user = JSON.parse(localStorage.getItem('user'));
                if (user && config.url.indexOf(current_url) === 0) {
                    config.headers.Authorization = 'Bearer ' + user.token;
                }
                return config;
            },
            responseError: function (res) {
                // Yêu cầu tải tệp nhận lỗi dưới dạng Blob: đọc ra JSON để lấy thông báo
                if (res.data instanceof Blob) {
                    return $q.when(res.data.text()).then(function (chu) {
                        try { res.data = JSON.parse(chu); } catch (e) { res.data = null; }
                        return baoLoi(res);
                    });
                }
                return baoLoi(res);
            }
        };
    });
});

/* 3500000000 -> "3,5 tỷ"; 15000000 -> "15 triệu" */
chung.filter('tien', function () {
    return function (so) {
        if (so === null || so === undefined) return '—';
        var dinhDang = function (x) { return x.toLocaleString('vi-VN', { maximumFractionDigits: 2 }); };
        if (so >= 1e9) return dinhDang(so / 1e9) + ' tỷ';
        if (so >= 1e6) return dinhDang(so / 1e6) + ' triệu';
        return dinhDang(so) + ' đ';
    };
});

/* Số tiền đầy đủ cho hợp đồng, hóa đơn: 1100000000 -> "1.100.000.000 đ" */
chung.filter('dong', function () {
    return function (so) {
        return so === null || so === undefined ? '—' : so.toLocaleString('vi-VN') + ' đ';
    };
});

/* Đổi ngày giữa ô <input type="date"> (đối tượng Date) và API (chuỗi yyyy-MM-dd) */
chung.factory('Ngay', function ($filter) {
    return {
        gui: function (ngay) { return ngay ? $filter('date')(ngay, 'yyyy-MM-dd') : null; },
        doc: function (chuoi) { return chuoi ? new Date(chuoi) : null; }
    };
});

/* Ảnh minh họa trong img/: anh-1..4 là tòa nhà, anh-5..7 là nội thất */
chung.filter('anhMau', function () {
    return function (ma, soAnh) { return 'img/anh-' + ((ma || 0) % (soAnh || 7) + 1) + '.jpg'; };
});

chung.filter('mauTrangThai', function () {
    var mau = {
        'Còn trống': 'success', 'Đang giao dịch': 'warning', 'Đã bán': 'secondary', 'Đã thuê': 'secondary',
        'Nháp': 'secondary', 'Chờ duyệt': 'warning', 'Đã duyệt': 'success', 'Trả lại': 'danger', 'Đã giao dịch': 'info',
        'Đang mở bán': 'success', 'Sắp mở bán': 'warning', 'Hoàn thành': 'info',
        'Chưa nộp': 'secondary', 'Đã xác minh': 'success', 'Từ chối': 'danger',
        'Chờ ký': 'warning', 'Đã ký': 'success', 'Đã hủy': 'danger', 'Đã thanh lý': 'info',
        'Chưa thanh toán': 'warning', 'Đã thanh toán': 'success', 'Chờ chi trả': 'warning', 'Đã chi trả': 'success',
        'Mới': 'primary', 'Đã liên hệ': 'info', 'Đã đóng': 'secondary'
    };
    return function (trangThai) { return 'badge-' + (mau[trangThai] || 'light'); };
});

/* <bds-header trang="index">: menu thay đổi theo vai trò, kèm số thông báo chưa đọc */
chung.directive('bdsHeader', function (Auth, $http, $rootScope) {
    var menu = {
        KHACH_VANG_LAI: [['timtin', 'Tìm căn hộ']],
        KHACH_HANG: [['timtin', 'Tìm căn hộ'], ['yeucau', 'Yêu cầu'], ['hopdong', 'Hợp đồng'], ['hoadon', 'Hóa đơn'],
            ['kyc', 'Xác minh KYC']],
        MOI_GIOI: [['index', 'Căn hộ'], ['duan', 'Dự án'], ['tindang', 'Tin đăng'], ['yeucau', 'Yêu cầu'],
            ['hopdong', 'Hợp đồng'], ['hoahong', 'Hoa hồng'], ['timtin', 'Trang công khai']],
        QUAN_TRI: [['index', 'Căn hộ'], ['duan', 'Dự án'], ['tindang', 'Duyệt tin'], ['duyetkyc', 'Duyệt KYC'],
            ['hopdong', 'Hợp đồng'], ['hoadon', 'Hóa đơn'], ['hoahong', 'Hoa hồng'], ['baocao', 'Báo cáo']]
    };
    return {
        restrict: 'E',
        scope: { trang: '@' },
        template:
            '<div class="topbar"><div class="container d-flex justify-content-between flex-wrap">' +
            '  <span>Hệ thống quản lý bất động sản</span>' +
            '  <span ng-if="user"><a href="thongbao.html">Thông báo<span class="badge badge-danger ml-1" ng-if="soChuaDoc">{{soChuaDoc}}</span></a>' +
            '    · <b>{{user.hoTen}}</b> · {{tenVaiTro}} · <a href="" ng-click="dangXuat()">Đăng xuất</a></span>' +
            '  <span ng-if="!user"><a href="dangnhap.html">Đăng nhập</a></span>' +
            '</div></div>' +
            '<header class="header"><div class="container d-flex align-items-center justify-content-between flex-wrap">' +
            '  <a class="logo" ng-href="{{trangChu}}">Nhà<span>Việt</span></a>' +
            '  <nav class="menu">' +
            '    <a ng-repeat="m in menu" ng-href="{{m[0]}}.html" ng-class="{active: trang === m[0]}">{{m[1]}}</a>' +
            '  </nav>' +
            '</div></header>',
        link: function (scope) {
            scope.user = Auth.user();
            scope.dangXuat = Auth.dangXuat;
            scope.trangChu = Auth.trangChu();
            scope.menu = menu[Auth.vaiTro() || 'KHACH_VANG_LAI'];
            scope.tenVaiTro = { QUAN_TRI: 'Quản trị', MOI_GIOI: 'Môi giới', KHACH_HANG: 'Khách hàng' }[Auth.vaiTro()];

            function demThongBao() {
                if (!scope.user) return;
                $http.post(current_url + '/api/ThongBao/danh-sach', { chiChuaDoc: true, trang: 1, soDong: 1 }, { imLang: true })
                    .then(function (response) { scope.soChuaDoc = response.data.soChuaDoc; });
            }
            demThongBao();
            // Trang thông báo phát sự kiện này sau khi đánh dấu đã đọc
            scope.$on('$destroy', $rootScope.$on('thongBaoDaDoi', demThongBao));
        }
    };
});

chung.directive('bdsFooter', function () {
    return {
        restrict: 'E',
        template: '<footer class="footer"><div class="container">Bài tập Quản lý bất động sản · Ảnh: Wikimedia Commons (<a href="img/NGUON.md">nguồn</a>)</div></footer>'
    };
});

/* Ảnh không tải được (tin mẫu chưa có tệp thật) thì thay bằng ảnh nội thất minh họa */
chung.directive('img', function () {
    return {
        restrict: 'E',
        link: function (scope, element) {
            element.on('error', function () {
                var src = element.attr('src') || '';
                // Ảnh giấy tờ KYC (blob:) không được thay bằng ảnh minh họa
                if (src.indexOf('img/') === 0 || src.indexOf('blob:') === 0) return;
                // Cộng mã ký tự để các ảnh khác đường dẫn nhận ảnh thay thế khác nhau
                var tong = src.split('').reduce(function (t, c) { return t + c.charCodeAt(0); }, 0);
                element.attr('src', 'img/anh-' + (5 + tong % 3) + '.jpg');
            });
        }
    };
});

/* <bds-phan-trang tong="ketQua.tongSoBanGhi" loc="loc" tai="Tai()"> */
chung.directive('bdsPhanTrang', function () {
    return {
        restrict: 'E',
        scope: { tong: '=', loc: '=', tai: '&' },
        template:
            '<div class="d-flex align-items-center justify-content-between mt-3" ng-if="tong > 0">' +
            '  <span class="text-muted">{{tong}} kết quả</span>' +
            '  <span>' +
            '    <button class="btn btn-sm btn-outline-secondary" ng-click="chuyen(-1)" ng-disabled="loc.trang <= 1">‹ Trước</button>' +
            '    <span class="mx-2">Trang {{loc.trang}} / {{soTrang()}}</span>' +
            '    <button class="btn btn-sm btn-outline-secondary" ng-click="chuyen(1)" ng-disabled="loc.trang >= soTrang()">Sau ›</button>' +
            '  </span>' +
            '</div>',
        link: function (scope) {
            scope.soTrang = function () { return Math.max(1, Math.ceil(scope.tong / scope.loc.soDong)); };
            scope.chuyen = function (buoc) {
                scope.loc.trang += buoc;
                scope.tai();
            };
        }
    };
});

/* Chọn tệp: <input type="file" bds-tep="Chon(tep)"> */
chung.directive('bdsTep', function () {
    return {
        restrict: 'A',
        scope: { chon: '&bdsTep' },
        link: function (scope, element) {
            element.on('change', function () {
                var tep = element[0].files[0];
                if (tep) scope.$apply(function () { scope.chon({ tep: tep }); });
                element.val('');
            });
        }
    };
});

/* Tải tệp lên và tải tệp về. Tải về qua $http để gửi kèm token. */
chung.factory('Tep', function ($http) {
    function guiForm(duongDan, truong) {
        var form = new FormData();
        angular.forEach(truong, function (giaTri, ten) {
            if (giaTri !== null && giaTri !== undefined) form.append(ten, giaTri);
        });
        return $http.post(current_url + duongDan, form, {
            headers: { 'Content-Type': undefined },
            transformRequest: angular.identity
        });
    }
    function luuVeMay(tenTep) {
        return function (res) {
            var link = document.createElement('a');
            link.href = URL.createObjectURL(res.data);
            link.download = tenTep;
            link.click();
            URL.revokeObjectURL(link.href);
        };
    }
    return {
        guiForm: guiForm,
        gui: function (duongDan, tep) { return guiForm(duongDan, { tep: tep }); },
        // POST kèm bộ lọc (CSV, báo cáo PDF)
        taiVe: function (duongDan, boLoc, tenTep) {
            return $http.post(current_url + duongDan, boLoc, { responseType: 'blob' }).then(luuVeMay(tenTep));
        },
        // GET (PDF hợp đồng, hóa đơn)
        taiGet: function (duongDan, tenTep) {
            return $http.get(current_url + duongDan, { responseType: 'blob' }).then(luuVeMay(tenTep));
        },
        // Ảnh cần token: trả về địa chỉ blob: để gán vào <img>
        layAnh: function (duongDan) {
            return $http.get(current_url + duongDan, { responseType: 'blob', imLang: true }).then(function (res) {
                return URL.createObjectURL(res.data);
            });
        }
    };
});
