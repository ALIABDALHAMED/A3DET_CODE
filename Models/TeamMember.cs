using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace A3DET_CODE.Models
{
	public class TeamMember
	{
		[Key]
		public int Id { get; set; }

		[Required]
		public int TeamId { get; set; }

		[Required]
		public string UserId { get; set; } = string.Empty;

		[Required]
		public string Role { get; set; } = "Member"; // Leader, Member

		public DateTime JoinedAt { get; set; }

		// Navigation Properties
		[ForeignKey(nameof(TeamId))]
		public virtual Team Team { get; set; } = null!;

		[ForeignKey(nameof(UserId))]
		public virtual ApplicationUser User { get; set; } = null!;
	}
}