namespace Model;

public class ThongBaoTimKiemModel : LocPhanTrangModel
{
    public bool ChiChuaDoc { get; set; }
}

public class ThongBaoModel
{
    public int MaThongBao { get; set; }
    public string TieuDe { get; set; } = "";
    public string NoiDung { get; set; } = "";
    public string KenhGui { get; set; } = "";
    public bool DaDoc { get; set; }
    public DateTime NgayTao { get; set; }
}

public class ThongBaoKetQuaModel : PhanTrangModel<ThongBaoModel>
{
    public int SoChuaDoc { get; set; }
}
