var app = angular.module('AppBatDongSan', ['Chung']);

app.controller('CanHoCtrl', function ($scope, $http, Auth, Tep) {
    if (!Auth.batBuocDangNhap(['QUAN_TRI', 'MOI_GIOI'])) return;
    var api = current_url + '/api/CanHo';

    $scope.laAdmin = Auth.laAdmin();
    $scope.laMoiGioi = Auth.laMoiGioi();
    $scope.loc = { loaiGiaoDich: 'Bán', trangThai: '', sapXep: 'moi_nhat', trang: 1, soDong: 12 };

    $scope.Tai = function () {
        $http.post(api + '/tim-kiem', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.TaiDuAn = function () {
        $http.post(current_url + '/api/DuAn/tim-kiem', { sapXep: 'ten', trang: 1, soDong: 100 }).then(function (response) {
            $scope.dsDuAn = response.data.duLieu;
        });
    };

    $scope.Them = function () {
        $scope.form = { maDuAn: $scope.loc.maDuAn, tang: 1, soPhongNgu: 1, soPhongTam: 1 };
    };

    $scope.Sua = function (canHo) {
        $scope.form = angular.copy(canHo);
    };

    $scope.Dong = function () {
        $scope.form = null;
    };

    $scope.Luu = function () {
        var yeuCau = $scope.form.maCanHo
            ? $http.put(api + '/cap-nhat/' + $scope.form.maCanHo, $scope.form)
            : $http.post(api + '/them', $scope.form);
        yeuCau.then(function () {
            $scope.Dong();
            $scope.Tai();
        });
    };

    $scope.Xoa = function (canHo) {
        if (!confirm('Xóa căn hộ ' + canHo.maSoCan + '?')) return;
        $http.delete(api + '/xoa-mem/' + canHo.maCanHo).then($scope.Tai);
    };

    $scope.NhapCsv = function (tep) {
        $scope.loiCsv = null;
        Tep.gui('/api/CanHo/nhap-csv', tep).then(function (response) {
            alert('Đã nhập ' + response.data.soDaNhap + ' căn hộ.');
            $scope.Tim();
        }, function (res) {
            $scope.loiCsv = res.data && res.data.danhSachLoi;
        });
    };

    $scope.XuatCsv = function () {
        Tep.taiVe('/api/CanHo/xuat-csv', $scope.loc, 'can-ho.csv');
    };

    $scope.TaiDuAn();
    $scope.Tai();
});
