var app = angular.module('AppBatDongSan', ['Chung']);

/* chitiettin.html?id=10 : khách vãng lai xem được tin Đã duyệt; các nút hiện theo vai trò */
app.controller('ChiTietTinCtrl', function ($scope, $http, Auth) {
    var api = current_url + '/api/TinDang';
    var id = new URLSearchParams(window.location.search).get('id');
    var user = Auth.user();

    $scope.host = current_url;
    $scope.laAdmin = Auth.laAdmin();
    $scope.laKhach = Auth.laKhach();
    $scope.khachVangLai = !user;
    $scope.trangMenu = Auth.laAdmin() || Auth.laMoiGioi() ? 'tindang' : 'timtin';
    $scope.duyet = { tyLeHoaHong: null };
    $scope.yeuCau = { noiDung: '' };
    $scope.tenHanhDong = {
        TAO_TIN: 'Tạo tin', SUA_TIN: 'Sửa tin', GUI_DUYET_TIN: 'Gửi duyệt',
        DUYET_TIN: 'Duyệt tin', TRA_LAI_TIN: 'Trả lại', XOA_TIN: 'Xóa tin'
    };

    $scope.Chon = function (anh) {
        $scope.anhChon = anh;
    };

    $scope.LoadTin = function () {
        $http.get(api + '/chi-tiet/' + id).then(function (response) {
            var tin = response.data;
            $scope.tin = tin;
            $scope.anhChon = tin.hinhAnh[0];
            $scope.laChu = Auth.laMoiGioi() && user.maMoiGioi === tin.maMoiGioi;
            $scope.lapDuocHopDong = ($scope.laChu || $scope.laAdmin) &&
                tin.trangThai === 'Đã duyệt' && tin.trangThaiCanHo === 'Còn trống';
            // Lịch sử chỉ dành cho người đăng và Admin
            if ($scope.laChu || $scope.laAdmin) $scope.LoadLichSu();
        });
    };

    $scope.LoadLichSu = function () {
        $http.get(api + '/lich-su/' + id).then(function (response) {
            $scope.lichSu = response.data;
        });
    };

    $scope.GuiDuyet = function () {
        $http.post(api + '/' + id + '/gui-duyet', {}).then($scope.LoadTin);
    };

    $scope.Duyet = function () {
        $http.post(api + '/' + id + '/duyet', $scope.duyet).then($scope.LoadTin);
    };

    $scope.TraLai = function () {
        var lyDo = prompt('Lý do trả lại tin:');
        if (!lyDo) return;
        $http.post(api + '/' + id + '/tra-lai', { lyDo: lyDo }).then($scope.LoadTin);
    };

    $scope.Xoa = function () {
        if (!confirm('Xóa tin đăng này?')) return;
        $http.delete(api + '/xoa-mem/' + id).then(function () {
            window.location.href = 'tindang.html';
        });
    };

    $scope.GuiYeuCau = function () {
        $http.post(current_url + '/api/YeuCau/gui', { maTinDang: Number(id), noiDung: $scope.yeuCau.noiDung }).then(function () {
            $scope.daGui = true;
        });
    };

    $scope.LoadTin();
});
