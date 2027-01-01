var app = angular.module('AppBatDongSan', ['Chung']);

/* Báo cáo tổng quan cho Admin */
app.controller('BaoCaoCtrl', function ($scope, $http, Auth, Ngay, Tep) {
    if (!Auth.batBuocDangNhap(['QUAN_TRI'])) return;
    var api = '/api/BaoCao/tong-quan';
    var homNay = new Date();

    // Mặc định 12 tháng gần nhất
    $scope.khoang = { tuNgay: new Date(homNay.getFullYear(), homNay.getMonth() - 11, 1), denNgay: homNay };
    // Mỗi biểu đồ chỉ vẽ một chỉ số để không lẫn thang đo
    $scope.chiSo = [
        { ma: 'doanhThu', ten: 'Doanh thu' },
        { ma: 'giaTriHopDong', ten: 'Giá trị hợp đồng' },
        { ma: 'hoaHong', ten: 'Hoa hồng' },
        { ma: 'soHopDong', ten: 'Số hợp đồng' }
    ];
    $scope.xem = { chiSo: $scope.chiSo[0] };

    function KhoangNgay() {
        return { tuNgay: Ngay.gui($scope.khoang.tuNgay), denNgay: Ngay.gui($scope.khoang.denNgay) };
    }

    function LonNhat(ds, truong) {
        return Math.max.apply(null, ds.map(function (x) { return x[truong]; }).concat(0));
    }

    $scope.Tai = function () {
        $http.post(current_url + api, KhoangNgay()).then(function (response) {
            $scope.baoCao = response.data;
            $scope.tinNhieuNhat = LonNhat(response.data.tinTheoTrangThai, 'soLuong');
            $scope.TinhCot();
        });
    };

    $scope.TinhCot = function () {
        $scope.lonNhat = LonNhat($scope.baoCao.theoThang, $scope.xem.chiSo.ma);
    };

    // Độ dài cột theo phần trăm so với giá trị lớn nhất
    $scope.PhanTram = function (giaTri, lonNhat) {
        return lonNhat ? Math.round(giaTri / lonNhat * 1000) / 10 : 0;
    };

    $scope.TaiPdf = function () {
        Tep.taiVe(api + '/pdf', KhoangNgay(), 'bao-cao.pdf');
    };

    $scope.Tai();
});
