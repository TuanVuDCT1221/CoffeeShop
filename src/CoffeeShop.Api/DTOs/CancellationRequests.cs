using System.ComponentModel.DataAnnotations;
namespace CoffeeShop.Api.DTOs;
public record CreateCancellationRequest([Range(1,long.MaxValue)] long ExpectedOrderVersion,
    [Required,StringLength(500)] string Reason,bool WholeOrder=false,List<int>? ItemIds=null);
public record ReviewCancellationRequest([Range(1,long.MaxValue)] long ExpectedVersion,bool Approve,
    [Required,StringLength(500)] string Reason);
