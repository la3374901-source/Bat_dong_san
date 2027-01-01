var app = angular.module('AppBatDongSan', ['Chung']);

/* Admin theo dõi và chi trả hoa hồng; môi giới xem hoa hồng và doanh thu của mình */
app.controller('HoaHongCtrl', function ($scope, $http, Auth, Ngay) {
    if (!Auth.batBuocDangNhap(['QUAN_TRI', 'MOI_GIOI'])) return;
    var api = current_url + '/api/HoaHong';
    $scope.laAdmin = Auth.laAdmin();
    $scope.loc = { trangThai: '', trang: 1, soDong: 10 };
    $scope.khoang = {};

    function KhoangNgay() {
        return { tuNgay: Ngay.gui($scope.khoang.tuNgay), denNgay: Ngay.gui($scope.khoang.denNgay) };
    }

    $scope.Tai = function () {
        $http.post(api + '/danh-sach', angular.extend({}, $scope.loc, KhoangNgay())).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.TaiDoanhThu = function () {
        if ($scope.laAdmin) return;
        $http.post(api + '/doanh-thu-ca-nhan', KhoangNgay()).then(function (response) {
            $scope.doanhThu = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
        $scope.TaiDoanhThu();
    };

    $scope.ChiTra = function (hoaHong) {
        if (!confirm('Xác nhận đã chi trả hoa hồng cho ' + hoaHong.tenMoiGioi + '?')) return;
        $http.post(api + '/' + hoaHong.maHoaHong + '/chi-tra', {}).then($scope.Tai);
    };

    $scope.Tim();
});
