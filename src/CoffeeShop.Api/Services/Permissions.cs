namespace CoffeeShop.Api.Services;
public static class Permissions
{
    public static readonly string[] EmployeeRoles = ["Staff", "Cashier", "Server", "Barista"];
    public static readonly string[] AllRoles = ["Admin", "Staff", "Cashier", "Server", "Barista"];
    public static readonly string[] ServeRoles = ["Admin", "Staff", "Server", "Cashier"];
    public static readonly string[] PrepareRoles = ["Admin", "Barista"];
    public static readonly string[] CashRoles = ["Admin", "Staff", "Cashier"];
}
