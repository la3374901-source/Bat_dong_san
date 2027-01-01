namespace BLL.Helper;

/// <summary>Lỗi nghiệp vụ phát hiện ở API; middleware trả đúng mã HTTP kèm thông báo.</summary>
public class NghiepVuException : Exception
{
    public int MaTrangThai { get; }

    public NghiepVuException(int maTrangThai, string thongBao) : base(thongBao) => MaTrangThai = maTrangThai;

    public static NghiepVuException XungDot(string thongBao) => new(409, thongBao);
}
