using CoffeeShop.Domain;

namespace CoffeeShop.Tests;

public sealed class OrderLifecycleTests
{
    [Theory]
    [InlineData(OrderStatus.Pending, OrderStatus.Completed)]
    [InlineData(OrderStatus.Open, OrderStatus.Completed)]
    [InlineData(OrderStatus.Completed, OrderStatus.Open)]
    [InlineData(OrderStatus.Cancelled, OrderStatus.Open)]
    [InlineData(OrderStatus.Rejected, OrderStatus.Open)]
    [InlineData(OrderStatus.Expired, OrderStatus.Open)]
    public void RejectsSkippedAndTerminalTransitions(OrderStatus from, OrderStatus to) =>
        Assert.False(OrderLifecycle.CanTransition(from, to, true));

    [Fact]
    public void DispatchRequiresDelivery()
    {
        Assert.False(OrderLifecycle.CanTransition(OrderStatus.Ready, OrderStatus.OutForDelivery, false));
        Assert.True(OrderLifecycle.CanTransition(OrderStatus.Ready, OrderStatus.OutForDelivery, true));
    }
}
