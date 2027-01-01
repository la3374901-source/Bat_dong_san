var app = angular.module('AppBatDongSan', ['Chung']);

/* Khách xem yêu cầu đã gửi; môi giới xử lý yêu cầu gửi tới tin của mình */
app.controller('YeuCauCtrl', function ($scope, $http, Auth) {
    if (!Auth.batBuocDangNhap(['MOI_GIOI', 'KHACH_HANG'])) return;
    var api = current_url + '/api/YeuCau';
    $scope.laMoiGioi = Auth.laMoiGioi();
    $scope.loc = { trangThai: '', trang: 1, soDong: 10 };

    $scope.Tai = function () {
        $http.post(api + '/danh-sach', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.DoiTrangThai = function (yeuCau, trangThai) {
        $http.put(api + '/' + yeuCau.maYeuCau + '/trang-thai', { trangThai: trangThai }).then($scope.Tai);
    };

    $scope.Tai();
});
