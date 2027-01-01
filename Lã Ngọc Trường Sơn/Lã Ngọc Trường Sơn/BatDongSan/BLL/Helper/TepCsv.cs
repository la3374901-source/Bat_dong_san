using System.Text;

namespace BLL.Helper;

/// <summary>Đọc/ghi CSV UTF-8. Chấp nhận dấu phân cách ',' hoặc ';' (Excel tiếng Việt).</summary>
public static class TepCsv
{
    private const int SoDongToiDa = 5000;

    public sealed record DongCsv(int Dong, Dictionary<string, string> GiaTri);

    public static (char PhanCach, List<DongCsv> Dong) Doc(Stream stream, string[] cotBatBuoc, string[] cotTuyChon)
    {
        string noiDung;
        try
        {
            using var reader = new StreamReader(stream, new UTF8Encoding(false, throwOnInvalidBytes: true),
                detectEncodingFromByteOrderMarks: true);
            noiDung = reader.ReadToEnd();
        }
        catch (DecoderFallbackException)
        {
            throw new ArgumentException("Tệp phải được lưu dạng CSV UTF-8.");
        }

        var tieuDe = noiDung.Split('\n', 2)[0];
        var phanCach = tieuDe.Count(c => c == ';') > tieuDe.Count(c => c == ',') ? ';' : ',';
        var banGhi = TachBanGhi(noiDung, phanCach);
        if (banGhi.Count < 2)
        {
            throw new ArgumentException("Tệp CSV không có dữ liệu.");
        }

        var cot = banGhi[0].Select(c => c.Trim()).ToList();
        var thieu = cotBatBuoc.Where(c => !cot.Contains(c, StringComparer.OrdinalIgnoreCase)).ToList();
        if (thieu.Count > 0)
        {
            throw new ArgumentException($"Tệp CSV thiếu cột: {string.Join(", ", thieu)}.");
        }

        var ketQua = new List<DongCsv>();
        for (var i = 1; i < banGhi.Count; i++)
        {
            if (banGhi[i].All(string.IsNullOrWhiteSpace)) continue;

            var giaTri = new Dictionary<string, string>();
            foreach (var ten in cotBatBuoc.Concat(cotTuyChon))
            {
                var viTri = cot.FindIndex(c => c.Equals(ten, StringComparison.OrdinalIgnoreCase));
                if (viTri >= 0)
                {
                    giaTri[ten] = viTri < banGhi[i].Count ? banGhi[i][viTri].Trim() : "";
                }
            }
            ketQua.Add(new DongCsv(i + 1, giaTri));
        }

        if (ketQua.Count == 0) throw new ArgumentException("Tệp CSV không có dữ liệu.");
        if (ketQua.Count > SoDongToiDa) throw new ArgumentException($"Mỗi lần nhập tối đa {SoDongToiDa} dòng.");
        return (phanCach, ketQua);
    }

    private static List<List<string>> TachBanGhi(string s, char phanCach)
    {
        var banGhi = new List<List<string>>();
        var dong = new List<string>();
        var o = new StringBuilder();
        var trongNhay = false;

        for (var i = 0; i < s.Length; i++)
        {
            var c = s[i];
            if (trongNhay)
            {
                if (c != '"') o.Append(c);
                else if (i + 1 < s.Length && s[i + 1] == '"') { o.Append('"'); i++; }
                else trongNhay = false;
            }
            else if (c == '"') trongNhay = true;
            else if (c == phanCach) { dong.Add(o.ToString()); o.Clear(); }
            else if (c == '\n')
            {
                dong.Add(o.ToString()); o.Clear();
                banGhi.Add(dong);
                dong = new List<string>();
            }
            else if (c != '\r') o.Append(c);
        }

        if (trongNhay) throw new ArgumentException("Tệp CSV sai định dạng: thiếu dấu nháy đóng.");
        if (o.Length > 0 || dong.Count > 0)
        {
            dong.Add(o.ToString());
            banGhi.Add(dong);
        }
        return banGhi;
    }

    /// <summary>Xuất CSV UTF-8 có BOM để Excel hiển thị đúng tiếng Việt.</summary>
    public static byte[] Ghi(string[] cot, IEnumerable<string?[]> dong)
    {
        var sb = new StringBuilder();
        sb.Append(string.Join(',', cot)).Append("\r\n");
        foreach (var d in dong)
        {
            sb.Append(string.Join(',', d.Select(Boc))).Append("\r\n");
        }
        return Encoding.UTF8.GetPreamble().Concat(Encoding.UTF8.GetBytes(sb.ToString())).ToArray();
    }

    private static string Boc(string? v)
    {
        if (string.IsNullOrEmpty(v)) return "";
        // Chặn công thức Excel cài trong dữ liệu (CSV injection).
        if (v[0] is '=' or '+' or '-' or '@' or '\t') v = "'" + v;
        return v.IndexOfAny(new[] { ',', ';', '"', '\r', '\n' }) >= 0 ? $"\"{v.Replace("\"", "\"\"")}\"" : v;
    }
}
