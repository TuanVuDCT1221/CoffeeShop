using MySql.Data.MySqlClient;

namespace CoffeeShop.Tests;

public sealed class DatabaseFactAttribute : FactAttribute
{
    public DatabaseFactAttribute()
    {
        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("COFFEESHOP_TEST_CONNECTION")))
            Skip = "Set COFFEESHOP_TEST_CONNECTION to an initialized development database.";
    }
}

public sealed class DatabaseIntegrationTests
{
    private static MySqlConnection Connection() => new(Environment.GetEnvironmentVariable("COFFEESHOP_TEST_CONNECTION"));

    [DatabaseFact]
    public async Task InitializedSchemaHasExpectedTablesViewsAndReconcilesInventory()
    {
        using var connection = Connection();
        await connection.OpenAsync();
        async Task<long> Count(string sql)
        {
            using var command = new MySqlCommand(sql, connection);
            return Convert.ToInt64(await command.ExecuteScalarAsync());
        }
        Assert.Equal(59, await Count("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_type='BASE TABLE'"));
        Assert.Equal(2, await Count("SELECT COUNT(*) FROM information_schema.views WHERE table_schema=DATABASE()"));
        Assert.Equal(0, await Count("SELECT COUNT(*) FROM v_inventory_reconciliation WHERE difference_qty<>0"));
        Assert.Equal(3, await Count("SELECT COUNT(*) FROM recipes WHERE is_active=1"));
    }

    [DatabaseFact]
    public async Task ServerRejectsNegativeInventory()
    {
        using var connection = Connection();
        await connection.OpenAsync();
        using var transaction = connection.BeginTransaction();
        try
        {
            using var command = new MySqlCommand("UPDATE ingredients SET current_stock=-1 WHERE id=(SELECT id FROM (SELECT MIN(id) id FROM ingredients) seed)", connection, transaction);
            var error = await Assert.ThrowsAsync<MySqlException>(() => command.ExecuteNonQueryAsync());
            Assert.Equal(3819, error.Number); // CHECK constraint violation, not merely SQL syntax failure.
        }
        finally { await transaction.RollbackAsync(); }
    }
}
