var app = angular.module('AppBatDongSan', ['Chung']);

/* Khách hàng nộp hồ sơ xác minh và xem kết quả */
app.controller('KycCtrl', function ($scope, $http, Auth, Tep) {
    if (!Auth.batBuocDangNhap(['KHACH_HANG'])) return;
    $scope.form = { soCccd: '', loaiGiayTo: 'CCCD' };
    $scope.tep = {};

    $scope.Chon = function (ten, tep) {
        $scope.tep[ten] = tep;
    };

    $scope.Tai = function () {
        $http.get(current_url + '/api/Kyc/cua-toi').then(function (response) {
            $scope.danhSach = response.data;
            // Đang chờ duyệt hoặc đã xác minh thì không cần nộp nữa
            $scope.duocNop = !response.data.some(function (h) {
                return h.trangThai === 'Chờ duyệt' || h.trangThai === 'Đã xác minh';
            });
        });
    };

    $scope.Nop = function () {
        if (!$scope.tep.anhMatTruoc || !$scope.tep.anhMatSau) {
            alert('Hãy chọn ảnh mặt trước và mặt sau.');
            return;
        }
        var truong = angular.extend({}, $scope.form, $scope.tep);
        Tep.guiForm('/api/Kyc/nop', truong).then(function () {
            alert('Đã nộp hồ sơ. Vui lòng chờ quản trị viên duyệt.');
            $scope.tep = {};
            $scope.Tai();
        });
    };

    $scope.Tai();
});
