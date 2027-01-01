var app = angular.module('AppBatDongSan', ['Chung']);

app.controller('DuAnCtrl', function ($scope, $http, Auth, Tep) {
    if (!Auth.batBuocDangNhap(['QUAN_TRI', 'MOI_GIOI'])) return;
    var api = current_url + '/api/DuAn';

    $scope.laAdmin = Auth.laAdmin();
    $scope.loc = { trangThai: '', sapXep: 'moi_nhat', trang: 1, soDong: 10 };

    $scope.Tai = function () {
        $http.post(api + '/tim-kiem', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.Them = function () {
        $scope.form = { tongSoCan: 0, trangThai: 'Sắp mở bán' };
    };

    $scope.Sua = function (duAn) {
        $scope.form = angular.copy(duAn);
    };

    $scope.Dong = function () {
        $scope.form = null;
    };

    $scope.Luu = function () {
        var yeuCau = $scope.form.maDuAn
            ? $http.put(api + '/cap-nhat/' + $scope.form.maDuAn, $scope.form)
            : $http.post(api + '/them', $scope.form);
        yeuCau.then(function () {
            $scope.Dong();
            $scope.Tai();
        });
    };

    $scope.Xoa = function (duAn) {
        if (!confirm('Xóa dự án ' + duAn.tenDuAn + ' và các căn hộ của nó?')) return;
        $http.delete(api + '/xoa-mem/' + duAn.maDuAn).then($scope.Tai);
    };

    $scope.NhapCsv = function (tep) {
        $scope.loiCsv = null;
        Tep.gui('/api/DuAn/nhap-csv', tep).then(function (response) {
            alert('Đã nhập ' + response.data.soDaNhap + ' dự án.');
            $scope.Tim();
        }, function (res) {
            $scope.loiCsv = res.data && res.data.danhSachLoi;
        });
    };

    $scope.XuatCsv = function () {
        Tep.taiVe('/api/DuAn/xuat-csv', $scope.loc, 'du-an.csv');
    };

    $scope.Tai();
});
