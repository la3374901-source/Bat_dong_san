var app = angular.module('AppBatDongSan', ['Chung']);

app.controller('ThongBaoCtrl', function ($scope, $http, $rootScope, Auth) {
    if (!Auth.batBuocDangNhap()) return;
    var api = current_url + '/api/ThongBao';
    $scope.loc = { chiChuaDoc: false, trang: 1, soDong: 10 };

    $scope.Tai = function () {
        $http.post(api + '/danh-sach', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    function CapNhatXong() {
        $rootScope.$emit('thongBaoDaDoi');
        $scope.Tai();
    }

    $scope.DaDoc = function (thongBao) {
        $http.put(api + '/' + thongBao.maThongBao + '/da-doc', {}).then(CapNhatXong);
    };

    $scope.DaDocTatCa = function () {
        $http.put(api + '/da-doc-tat-ca', {}).then(CapNhatXong);
    };

    $scope.Tai();
});
