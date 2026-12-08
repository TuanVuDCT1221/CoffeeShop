using MySqlConnector;
namespace CoffeeShop.Api.Data;

public static class SchemaUpgrade
{
    public static async Task Apply(string connectionString)
    {
        await using var c = new MySqlConnection(connectionString); await c.OpenAsync();
        await using var check = new MySqlCommand("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name='SchemaUpdates'", c);
        if (Convert.ToInt32(await check.ExecuteScalarAsync()) > 0)
        {
            await using var applied = new MySqlCommand("SELECT COUNT(*) FROM SchemaUpdates WHERE Name='RegisteredFeaturesV1'", c);
            if (Convert.ToInt32(await applied.ExecuteScalarAsync()) == 0)
                throw new InvalidOperationException("Có dấu hiệu nâng cấp dở dang. Kiểm tra schema trước khi chạy lại.");
        }
        else
        {
            await RemoveCheck(c,"OrderItems","CK_Item_Status");
            await Resource(c,"03_registered_features.sql");
        }
        await using var changes = new MySqlCommand("SELECT COUNT(*) FROM SchemaUpdates WHERE Name='OrderChangesV1'",c);
        if(Convert.ToInt32(await changes.ExecuteScalarAsync())==0)
        {
            await RemoveCheck(c,"Orders","CK_Order_Status");
            await RemoveCheck(c,"Orders","CK_Order_Cancel");
            await RemoveCheck(c,"OrderItems","CK_Item_Status");
            await Resource(c,"04_order_changes.sql");
        }
        await using var kitchen=new MySqlCommand("SELECT COUNT(*) FROM SchemaUpdates WHERE Name='KitchenCancellationsV1'",c);
        if(Convert.ToInt32(await kitchen.ExecuteScalarAsync())==0)await Resource(c,"05_kitchen_cancellations_images.sql");
        await using var cleanup=new MySqlCommand("SELECT COUNT(*) FROM SchemaUpdates WHERE Name='RemoveLegacyCancellationCodesV1'",c);
        if(Convert.ToInt32(await cleanup.ExecuteScalarAsync())==0)await Resource(c,"06_remove_legacy_cancellation_codes.sql");
        Console.WriteLine("Database đã cập nhật; không còn bảng mã hủy cũ.");
    }
    private static async Task Resource(MySqlConnection c,string name)
    {
        var assembly=typeof(SchemaUpgrade).Assembly;
        await using var stream=assembly.GetManifestResourceStream(assembly.GetManifestResourceNames().Single(n=>n.EndsWith(name)))!;
        using var reader=new StreamReader(stream);await Execute(c,await reader.ReadToEndAsync());
    }
    private static async Task RemoveCheck(MySqlConnection c,string table,string name)
    {
        await using var check=new MySqlCommand("SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() AND TABLE_NAME=@table AND CONSTRAINT_NAME=@name AND CONSTRAINT_TYPE='CHECK'",c);
        check.Parameters.AddWithValue("@table",table);check.Parameters.AddWithValue("@name",name);
        if(Convert.ToInt32(await check.ExecuteScalarAsync())>0)
        {
            await using var drop=new MySqlCommand($"ALTER TABLE `{table}` DROP CHECK `{name}`",c);await drop.ExecuteNonQueryAsync();
        }
    }
    public static async Task Execute(MySqlConnection connection, string sql)
    {
        sql = sql.Replace("DELIMITER $$", "").Replace("DELIMITER ;", "");
        foreach (var statement in sql.Split("$$", StringSplitOptions.RemoveEmptyEntries))
        {
            if (string.IsNullOrWhiteSpace(statement)) continue;
            await using var cmd = new MySqlCommand(statement, connection); await cmd.ExecuteNonQueryAsync();
        }
    }
}
