var app = angular.module('AppBatDongSan', ['Chung']);

/* Admin lập, sửa, xác nhận, hủy hóa đơn; khách hàng xem và tải PDF. hoadon.html?maHopDong=5 để lọc theo hợp đồng */
app.controller('HoaDonCtrl', function ($scope, $http, Auth, Tep) {
    if (!Auth.batBuocDangNhap(['QUAN_TRI', 'KHACH_HANG'])) return;
    var api = current_url + '/api/HoaDon';
    var maHopDong = Number(new URLSearchParams(window.location.search).get('maHopDong')) || null;

    $scope.laAdmin = Auth.laAdmin();
    $scope.maHopDong = maHopDong;
    $scope.loc = { trangThai: '', tuKhoa: '', maHopDong: maHopDong, trang: 1, soDong: 10 };

    $scope.Tai = function () {
        $http.post(api + '/danh-sach', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.Xem = function (hoaDon) {
        $http.get(api + '/chi-tiet/' + hoaDon.maHoaDon).then(function (response) {
            $scope.chiTiet = response.data;
        });
    };

    $scope.Dong = function () {
        $scope.chiTiet = null;
        $scope.form = null;
    };

    /* ----- Lập / sửa ----- */
    $scope.Them = function () {
        $scope.form = { maHopDong: maHopDong, dotThanhToan: 'Đợt 1', tienTruocThue: null, tienThue: 0 };
        // Chỉ hợp đồng Đã ký mới lập được hóa đơn
        $http.post(current_url + '/api/HopDong/danh-sach', { trangThai: 'Đã ký', trang: 1, soDong: 100 }).then(function (response) {
            $scope.hopDong = response.data.duLieu;
        });
    };

    $scope.Sua = function (hoaDon) {
        $scope.form = angular.copy(hoaDon);
    };

    $scope.Luu = function () {
        var f = $scope.form;
        var yeuCau = f.maHoaDon
            ? $http.put(api + '/cap-nhat/' + f.maHoaDon, f)
            : $http.post(api + '/lap', f);
        yeuCau.then(function () {
            $scope.form = null;
            $scope.Tai();
        });
    };

    $scope.ThanhToan = function (hoaDon) {
        if (!confirm('Xác nhận đã thu tiền hóa đơn ' + hoaDon.soHoaDon + '?')) return;
        $http.post(api + '/' + hoaDon.maHoaDon + '/xac-nhan-thanh-toan', {}).then($scope.Tai);
    };

    $scope.Huy = function (hoaDon) {
        var lyDo = prompt('Lý do hủy hóa đơn ' + hoaDon.soHoaDon + ':');
        if (!lyDo) return;
        $http.post(api + '/' + hoaDon.maHoaDon + '/huy', { lyDo: lyDo }).then($scope.Tai);
    };

    $scope.TaiPdf = function (hoaDon) {
        Tep.taiGet('/api/HoaDon/' + hoaDon.maHoaDon + '/pdf', hoaDon.soHoaDon + '.pdf');
    };

    $scope.Tai();
});
