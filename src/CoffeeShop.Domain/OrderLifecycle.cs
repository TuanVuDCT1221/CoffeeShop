namespace CoffeeShop.Domain;

public enum OrderStatus { Pending, Open, Ready, OutForDelivery, DeliveryFailed, Completed, Cancelled, Rejected, Expired }

public static class OrderLifecycle
{
    public static bool CanTransition(OrderStatus from, OrderStatus to, bool delivery) => (from, to) switch
    {
        (OrderStatus.Pending, OrderStatus.Open or OrderStatus.Cancelled or OrderStatus.Rejected or OrderStatus.Expired) => true,
        (OrderStatus.Open, OrderStatus.Ready or OrderStatus.Cancelled) => true,
        (OrderStatus.Ready, OrderStatus.Open or OrderStatus.Completed or OrderStatus.Cancelled) => true,
        (OrderStatus.Ready, OrderStatus.OutForDelivery) => delivery,
        (OrderStatus.OutForDelivery, OrderStatus.Completed or OrderStatus.DeliveryFailed) => delivery,
        (OrderStatus.DeliveryFailed, OrderStatus.OutForDelivery or OrderStatus.Cancelled) => delivery,
        _ => false
    };

    // Transition permission alone never authorizes completion: command handlers must
    // also lock and verify payment, handover, inventory and aggregate version.
}
