using Microsoft.AspNetCore.Mvc;
using ProductApi.Models;
using ProductApi.Services;
using System.Collections.Generic;

namespace ProductApi.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AppUserController : ControllerBase
    {
        private readonly IAppUserService _service;

        public AppUserController(IAppUserService service)
        {
            _service = service;
        }

        // GET: api/appusers
        [HttpGet]
        public ActionResult<IEnumerable<AppUser>> GetAll()
        {
            return Ok(_service.GetAll());
        }

        // GET: api/appusers/5
        [HttpGet("{id}")]
        public ActionResult<AppUser> GetById(int id)
        {
            var user = _service.GetById(id);
            if (user is null) return NotFound();
            return Ok(user);
        }

        // POST: api/appusers
        [HttpPost]
        public ActionResult<AppUser> Create(AppUser user)
        {
            var created = _service.Create(user);
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }

        // PUT: api/appusers/5
        [HttpPut("{id}")]
        public IActionResult Update(int id, AppUser user)
        {
            var success = _service.Update(id, user);
            if (!success) return NotFound();
            return NoContent();
        }

        // DELETE: api/appusers/5
        [HttpDelete("{id}")]
        public IActionResult Delete(int id)
        {
            var success = _service.Delete(id);
            if (!success) return NotFound();
            return NoContent();
        }
    }
}