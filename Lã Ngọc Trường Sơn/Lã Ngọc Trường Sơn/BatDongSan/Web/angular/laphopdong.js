var app = angular.module('AppBatDongSan', ['Chung']);

/* laphopdong.html?maTinDang=10 : môi giới / Admin lập hợp đồng từ tin đã duyệt */
app.controller('LapHopDongCtrl', function ($scope, $http, Auth, Ngay) {
    if (!Auth.batBuocDangNhap(['MOI_GIOI', 'QUAN_TRI'])) return;
    var maTinDang = Number(new URLSearchParams(window.location.search).get('maTinDang'));
    if (!maTinDang) {
        window.location.href = 'tindang.html';
        return;
    }
    $scope.form = { emailKhachHang: '', maMau: null, noiDung: '', tongGiaTri: null };
    // ng-model trong ng-if phải có dấu chấm, nếu không sẽ ghi vào scope con
    $scope.thoiHan = {};

    $http.get(current_url + '/api/TinDang/chi-tiet/' + maTinDang).then(function (response) {
        $scope.tin = response.data;
        $scope.choThue = response.data.loaiGiaoDich === 'Cho thuê';
        var loai = $scope.choThue ? 'Cho thuê' : 'Mua bán';
        $http.get(current_url + '/api/HopDong/mau', { params: { loaiHopDong: loai } }).then(function (res) {
            $scope.danhSachMau = res.data;
        });
    });

    $scope.KiemTraKhach = function () {
        $scope.khach = null;
        $scope.khongThay = false;
        if (!$scope.form.emailKhachHang) return;
        $http.get(current_url + '/api/KhachHang/tim-theo-email', {
            params: { email: $scope.form.emailKhachHang },
            imLang: true
        }).then(function (response) {
            $scope.khach = response.data;
        }, function () {
            $scope.khongThay = true;
        });
    };

    $scope.Luu = function () {
        var model = angular.extend({ maTinDang: maTinDang }, $scope.form, {
            ngayBatDau: Ngay.gui($scope.thoiHan.batDau),
            ngayKetThuc: $scope.choThue ? Ngay.gui($scope.thoiHan.ketThuc) : null
        });
        $http.post(current_url + '/api/HopDong/tao', model).then(function (response) {
            window.location.href = 'chitiethopdong.html?id=' + response.data.maHopDong;
        });
    };
});
