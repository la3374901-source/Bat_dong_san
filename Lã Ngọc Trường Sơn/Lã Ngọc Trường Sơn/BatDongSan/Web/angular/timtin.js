var app = angular.module('AppBatDongSan', ['Chung']);

/* Trang công khai: khách tìm tin Đã duyệt, không cần đăng nhập */
app.controller('TimTinCtrl', function ($scope, $http) {
    $scope.host = current_url;
    $scope.loc = { tuKhoa: '', tinhThanh: '', loaiGiaoDich: '', sapXep: 'moi_nhat', trang: 1, soDong: 12 };

    $scope.Tai = function () {
        $http.post(current_url + '/api/TinDang/tim-cong-khai', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.Tai();
});
