using System.ComponentModel.DataAnnotations;
namespace CoffeeShop.Api.DTOs;
public record PreparationRequest([Range(1,long.MaxValue)] long ExpectedOrderVersion,
    [Required, RegularExpression("^(Preparing|Done|Delivered)$")] string Status);
public record OpenShiftRequest([Range(typeof(decimal), "0", "999999999999999999")] decimal OpeningCash);
public record CloseShiftRequest([Range(1,long.MaxValue)] long ExpectedVersion,
    [Range(typeof(decimal), "0", "999999999999999999")] decimal CountedCash);
public record CashMovementRequest([Required, RegularExpression("^(In|Out)$")] string Type,
    [Range(typeof(decimal), "1", "999999999999999999")] decimal Amount, [Required, StringLength(500)] string Reason,
    [Range(1,long.MaxValue)] long ExpectedVersion);
public record DocumentVersionRequest([Range(1,long.MaxValue)] long ExpectedVersion);
public record IngredientRequest([Required,StringLength(100)] string Name, [Required,StringLength(20)] string Unit,
    [Range(typeof(decimal), "0", "999999999999.999", ParseLimitsInInvariantCulture = true, ConvertValueInInvariantCulture = true)] decimal ReorderLevel, bool IsActive = true, long? ExpectedVersion = null);
public record RecipeLineRequest([Range(1,int.MaxValue)] int IngredientId,
    [Range(typeof(decimal), "0.001", "999999999999.999", ParseLimitsInInvariantCulture = true, ConvertValueInInvariantCulture = true)] decimal Quantity);
public record RecipeRequest([Required,MaxLength(100)] List<RecipeLineRequest> Items);
public record ReceiptLineRequest([Range(1,int.MaxValue)] int IngredientId,
    [Range(typeof(decimal), "0.001", "999999999999.999", ParseLimitsInInvariantCulture = true, ConvertValueInInvariantCulture = true)] decimal Quantity,
    [Range(typeof(decimal), "0", "999999999999999999")] decimal UnitCost = 0);
public record GoodsReceiptRequest([Required,MinLength(1),MaxLength(100)] List<ReceiptLineRequest> Items, [StringLength(500)] string? Note);
public record StocktakeLineRequest([Range(1,int.MaxValue)] int IngredientId,
    [Range(typeof(decimal), "0", "999999999999.999", ParseLimitsInInvariantCulture = true, ConvertValueInInvariantCulture = true)] decimal CountedQuantity);
public record StocktakeRequest([Required,MinLength(1),MaxLength(500)] List<StocktakeLineRequest> Items,
    [StringLength(500)] string? Note, long? ExpectedVersion = null);
public record PaymentSettingRequest([StringLength(100)] string BankName, [StringLength(50)] string AccountNumber,
    [StringLength(100)] string AccountName);
