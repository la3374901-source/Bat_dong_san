var app = angular.module('AppBatDongSan', ['Chung']);

/* Danh sách hợp đồng: API tự lọc theo vai trò người đăng nhập */
app.controller('HopDongCtrl', function ($scope, $http, Auth) {
    if (!Auth.batBuocDangNhap()) return;
    $scope.laKhach = Auth.laKhach();
    $scope.loc = { trangThai: '', tuKhoa: '', trang: 1, soDong: 10 };

    $scope.Tai = function () {
        $http.post(current_url + '/api/HopDong/danh-sach', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.Tai();
});
