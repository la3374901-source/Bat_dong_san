var app = angular.module('AppBatDongSan', ['Chung']);

/* chitiethopdong.html?id=5 : xem, sửa điều khoản, gửi ký, ký bằng OTP, hủy, thanh lý, tải PDF */
app.controller('ChiTietHopDongCtrl', function ($scope, $http, Auth, Ngay, Tep) {
    if (!Auth.batBuocDangNhap()) return;
    var api = current_url + '/api/HopDong';
    var id = new URLSearchParams(window.location.search).get('id');

    $scope.laAdmin = Auth.laAdmin();
    $scope.laKhach = Auth.laKhach();
    $scope.ky = {};

    $scope.Tai = function () {
        $http.get(api + '/chi-tiet/' + id).then(function (response) {
            $scope.hd = response.data;
            $scope.chuaKy = response.data.trangThai === 'Nháp' || response.data.trangThai === 'Chờ ký';
            $scope.daKy = response.data.trangThai === 'Đã ký' || response.data.trangThai === 'Đã thanh lý';
            if (!$scope.laKhach) {
                $http.get(api + '/' + id + '/phien-ban').then(function (res) {
                    $scope.phienBan = res.data;
                });
            }
        });
    };

    function ThaoTac(duongDan, model) {
        $http.post(api + '/' + id + '/' + duongDan, model || {}).then($scope.Tai);
    }

    $scope.GuiKy = function () {
        if (confirm('Gửi hợp đồng cho khách hàng ký?')) ThaoTac('gui-ky');
    };

    $scope.Huy = function () {
        var lyDo = prompt('Lý do hủy hợp đồng:');
        if (lyDo) ThaoTac('huy', { lyDo: lyDo });
    };

    $scope.ThanhLy = function () {
        if (confirm('Thanh lý hợp đồng thuê? Căn hộ sẽ trở lại "Còn trống".')) ThaoTac('thanh-ly');
    };

    /* ----- Sửa điều khoản ----- */
    $scope.MoSua = function () {
        var hd = $scope.hd;
        $scope.sua = {
            noiDung: hd.noiDungBanChup,
            tongGiaTri: hd.tongGiaTri,
            ngayBatDau: Ngay.doc(hd.ngayBatDau),
            ngayKetThuc: Ngay.doc(hd.ngayKetThuc)
        };
    };

    $scope.DongSua = function () {
        $scope.sua = null;
    };

    $scope.LuuSua = function () {
        var model = angular.extend({}, $scope.sua, {
            ngayBatDau: Ngay.gui($scope.sua.ngayBatDau),
            ngayKetThuc: $scope.hd.loaiHopDong === 'Cho thuê' ? Ngay.gui($scope.sua.ngayKetThuc) : null
        });
        $http.put(api + '/sua-dieu-khoan/' + id, model).then(function () {
            $scope.sua = null;
            $scope.Tai();
        });
    };

    /* ----- Khách hàng ký ----- */
    $scope.GuiOtp = function () {
        $http.post(api + '/' + id + '/gui-otp', {}).then(function (response) {
            $scope.otp = response.data;
            // Ghi lại phiên bản khách đang đọc: hợp đồng bị sửa sau đó thì API từ chối ký
            $scope.ky.soPhienBan = $scope.hd.phienBanHienTai;
        });
    };

    $scope.Ky = function () {
        $http.post(api + '/' + id + '/ky', $scope.ky).then(function () {
            $scope.otp = null;
            alert('Ký hợp đồng thành công.');
            $scope.Tai();
        });
    };

    $scope.TaiPdf = function () {
        Tep.taiGet('/api/HopDong/' + id + '/tai-pdf', $scope.hd.soHopDong + '.pdf');
    };

    $scope.Tai();
});
