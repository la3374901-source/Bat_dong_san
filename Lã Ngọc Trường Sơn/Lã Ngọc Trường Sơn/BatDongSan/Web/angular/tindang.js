var app = angular.module('AppBatDongSan', ['Chung']);

app.controller('TinDangCtrl', function ($scope, $http, Auth) {
    if (!Auth.batBuocDangNhap(['QUAN_TRI', 'MOI_GIOI'])) return;

    $scope.laAdmin = Auth.laAdmin();
    $scope.laMoiGioi = Auth.laMoiGioi();
    // Admin mở trang là thấy ngay tin đang chờ duyệt
    $scope.loc = { trangThai: Auth.laAdmin() ? 'Chờ duyệt' : '', trang: 1, soDong: 10 };

    $scope.Tai = function () {
        $http.post(current_url + '/api/TinDang/danh-sach', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.Tai();
});
