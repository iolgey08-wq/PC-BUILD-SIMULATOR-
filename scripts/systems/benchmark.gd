extends Node
func run_benchmark(build: Dictionary) -> Dictionary:
 var cpu: Dictionary = build.get("cpu",{})
 var gpu: Dictionary = build.get("gpu",{})
 var ram: Dictionary = build.get("ram",{})
 var storage: Dictionary = build.get("storage",{})
 var cpu_score := int(cpu.get("performance",0))
 var gpu_score := int(gpu.get("performance",0))
 var ram_score := int(ram.get("performance",0))
 var storage_score := int(storage.get("performance",0))
 var gaming := int(gpu_score * 0.72 + cpu_score * 0.28)
 var productivity := int(cpu_score * 0.62 + ram_score * 0.22 + storage_score * 0.16)
 var overall := int(gaming * 0.65 + productivity * 0.35)
 var fps := int(gaming / 75.0)
 var cpu_watts := int(cpu.get("tdp",0))
 var gpu_watts := int(gpu.get("tdp",0))
 var estimated_power := cpu_watts + gpu_watts + 100
 return {
  "gaming":gaming,
  "productivity":productivity,
  "overall":overall,
  "estimated_fps_1080p":fps,
  "estimated_fps_1440p":int(fps * 0.68),
  "estimated_fps_4k":int(fps * 0.42),
  "estimated_power_watts":estimated_power,
  "estimated_cpu_temp":45 + int(cpu_watts / 8),
  "estimated_gpu_temp":40 + int(gpu_watts / 15),
  "grade":"S" if overall >= 18000 else "A" if overall >= 11000 else "B" if overall >= 6500 else "C" if overall > 0 else "—"
 }
