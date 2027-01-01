using System.Text.Json;
using System.Text.RegularExpressions;
using BLL.Helper;
using DAL;
using Model;

namespace BLL;

public class DuAnBLL : IDuAnBLL
{
    private static readonly string[] CotBatBuoc = { "KyHieuDuAn", "TenDuAn", "DiaChi", "PhuongXa", "TinhThanh", "ChuDauTu" };
    private static readonly string[] CotTuyChon = { "TongSoCan" };

    private readonly IDuAnDAL _dal;

    public DuAnBLL(IDuAnDAL dal) => _dal = dal;

    public DuAnChiTietModel Them(int maTaiKhoan, DuAnThemModel model)
    {
        model.KyHieuDuAn = model.KyHieuDuAn.Trim().ToUpperInvariant();
        return LayChiTiet(_dal.Them(maTaiKhoan, model));
    }

    public DuAnChiTietModel CapNhat(int maTaiKhoan, int maDuAn, DuAnCapNhatModel model)
    {
        _dal.CapNhat(maTaiKhoan, maDuAn, model);
        return LayChiTiet(maDuAn);
    }

    public void XoaMem(int maTaiKhoan, int maDuAn) => _dal.XoaMem(maTaiKhoan, maDuAn);

    public DuAnChiTietModel LayChiTiet(int maDuAn) =>
        _dal.LayChiTiet(maDuAn) ?? throw new KeyNotFoundException($"Không tìm thấy dự án có mã {maDuAn}.");

    public PhanTrangModel<DuAnModel> TimKiem(DuAnTimKiemModel model)
    {
        var data = _dal.TimKiem(model, out var tongSo);
        return new PhanTrangModel<DuAnModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public KetQuaNhapModel NhapCsv(int maTaiKhoan, Stream tep)
    {
        var (_, dong) = TepCsv.Doc(tep, CotBatBuoc, CotTuyChon);

        var loi = dong
            .Where(d => d.GiaTri["KyHieuDuAn"].Length > 0 && !Regex.IsMatch(d.GiaTri["KyHieuDuAn"], @"^[A-Za-z0-9_\-]+$"))
            .Select(d => new LoiNhapModel { Dong = d.Dong, Ma = d.GiaTri["KyHieuDuAn"], Loi = "Mã dự án phải không dấu, không khoảng trắng" })
            .ToList();
        if (loi.Count > 0) return new KetQuaNhapModel { DanhSachLoi = loi };

        var json = JsonSerializer.Serialize(dong.Select(d =>
        {
            var o = d.GiaTri.ToDictionary(x => x.Key, x => (object)x.Value);
            o["Dong"] = d.Dong;
            return o;
        }));
        return _dal.Nhap(maTaiKhoan, json);
    }

    public byte[] XuatCsv(DuAnTimKiemModel model)
    {
        var dong = new List<DuAnModel>();
        model.SoDong = 10_000;
        model.Trang = 1;
        int tongSo;
        do
        {
            dong.AddRange(_dal.TimKiem(model, out tongSo));
            model.Trang++;
        } while (dong.Count < tongSo);

        return TepCsv.Ghi(
            CotBatBuoc.Concat(CotTuyChon).Append("TrangThai").ToArray(),
            dong.Select(d => new[] { d.KyHieuDuAn, d.TenDuAn, d.DiaChi, d.PhuongXa, d.TinhThanh, d.ChuDauTu, d.TongSoCan.ToString(), d.TrangThai }));
    }
}
