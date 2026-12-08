using CoffeeShop.Api.Models;
using CoffeeShop.Api.Services;

namespace CoffeeShop.Tests;

public class BusinessRulesTests
{
    [Fact] public void TotalAndChangeUseSnapshotPrices()
    {
        var lines = new[] { new OrderItem { Quantity = 2, UnitPriceSnapshot = 30000 }, new OrderItem { Quantity = 1, UnitPriceSnapshot = 35000 } };
        Assert.Equal(95000, BusinessRules.Total(lines));
        Assert.Equal(5000, BusinessRules.Change("Cash", 95000, 100000));
        Assert.Null(BusinessRules.Change("BankTransfer", 95000, null));
    }
    [Theory]
    [InlineData(0)] [InlineData(-1)] [InlineData(1.5)]
    public void MoneyRejectsInvalidAmounts(decimal amount) => Assert.Throws<BusinessException>(() => BusinessRules.Money(amount));
    [Fact] public void InsufficientCashCannotBeAccepted() => Assert.Throws<BusinessException>(() => BusinessRules.Change("Cash", 95000, 90000));
    [Fact] public void ClosedOrStaleOrderCannotBeEdited()
    {
        Assert.Throws<BusinessException>(() => BusinessRules.Open(new Order { Status = "Paid", Version = 2 }, 2));
        Assert.Throws<BusinessException>(() => BusinessRules.Open(new Order { Version = 2 }, 1));
    }
}
