#!/usr/bin/env python3
"""
RCOM GPU Detection and Test Script
===================================

This script tests PyTorch GPU detection for AMD ROCm on Windows.
It reports detailed information about the GPU and performs basic
tensor operations to verify functionality.

Usage:
    python test-gpu.py [--verbose]

Environment Variables:
    HSA_OVERRIDE_GFX_VERSION: Override GPU architecture detection
        - "10.3.0" for gfx1030 (RX 6800/6900)
        - "11.0.0" for gfx1100 (RX 7900)
        - "11.0.1" for gfx1101 (RX 7800/7700)
"""

import sys
import os
import platform
import argparse
from typing import Optional


def print_header(title: str) -> None:
    print("\n" + "=" * 60)
    print(f"  {title}")
    print("=" * 60)


def print_section(title: str) -> None:
    print(f"\n--- {title} ---\n")


def check_environment_variables(verbose: bool = False) -> dict:
    env_vars = {
        "HSA_OVERRIDE_GFX_VERSION": os.environ.get("HSA_OVERRIDE_GFX_VERSION"),
        "ROCM_HOME": os.environ.get("ROCM_HOME"),
        "HIP_PATH": os.environ.get("HIP_PATH"),
        "CUDA_VISIBLE_DEVICES": os.environ.get("CUDA_VISIBLE_DEVICES"),
    }
    
    if verbose:
        print("Environment Variables:")
        for key, value in env_vars.items():
            status = value if value else "(not set)"
            print(f"  {key}: {status}")
    
    return env_vars


def test_import_torch() -> tuple[bool, Optional[str]]:
    try:
        import torch
        return True, torch.__version__
    except ImportError as e:
        return False, str(e)


def get_torch_info(torch_module) -> dict:
    info = {
        "version": torch_module.__version__,
        "cuda_available": False,
        "cuda_version": None,
        "rocm_version": None,
        "device_count": 0,
        "device_name": None,
        "device_capability": None,
        "gpu_arch": None,
    }
    
    try:
        info["cuda_available"] = torch_module.cuda.is_available()
        
        if info["cuda_available"]:
            info["device_count"] = torch_module.cuda.device_count()
            
            if info["device_count"] > 0:
                info["device_name"] = torch_module.cuda.get_device_name(0)
                
                try:
                    info["device_capability"] = torch_module.cuda.get_device_capability(0)
                except:
                    pass
                
                try:
                    props = torch_module.cuda.get_device_properties(0)
                    info["gpu_arch"] = getattr(props, "gcn_arch_name", None)
                    if info["gpu_arch"] is None:
                        info["gpu_arch"] = getattr(props, "arch", None)
                except:
                    pass
        
        try:
            info["rocm_version"] = torch_module.version.hip
        except:
            pass
            
    except Exception as e:
        info["error"] = str(e)
    
    return info


def run_tensor_test(torch_module, verbose: bool = False) -> tuple[bool, str]:
    try:
        if not torch_module.cuda.is_available():
            return False, "CUDA/ROCm not available"
        
        if verbose:
            print("Creating test tensors...")
        
        a = torch_module.randn(1000, 1000, device="cuda")
        b = torch_module.randn(1000, 1000, device="cuda")
        
        if verbose:
            print("Running matrix multiplication (1000x1000)...")
        
        c = torch_module.mm(a, b)
        
        if verbose:
            print("Running element-wise operations...")
        
        d = torch_module.sin(c) + torch_module.cos(c)
        
        if verbose:
            print("Transferring result to CPU...")
        
        result = d.cpu().numpy()
        
        return True, f"Success! Result shape: {result.shape}, dtype: {result.dtype}"
        
    except Exception as e:
        return False, f"Error: {str(e)}"


def run_memory_test(torch_module, verbose: bool = False) -> tuple[bool, str]:
    try:
        if not torch_module.cuda.is_available():
            return False, "CUDA/ROCm not available"
        
        if verbose:
            print("Testing GPU memory allocation...")
        
        torch_module.cuda.empty_cache()
        
        total_memory = torch_module.cuda.get_device_properties(0).total_memory
        allocated_before = torch_module.cuda.memory_allocated(0)
        
        test_tensor = torch_module.randn(100, 100, 100, device="cuda")
        allocated_after = torch_module.cuda.memory_allocated(0)
        
        del test_tensor
        torch_module.cuda.empty_cache()
        
        total_mb = total_memory / (1024 * 1024)
        used_mb = (allocated_after - allocated_before) / (1024 * 1024)
        
        return True, f"Total GPU Memory: {total_mb:.0f} MB (test allocated {used_mb:.2f} MB)"
        
    except Exception as e:
        return False, f"Error: {str(e)}"


def print_system_info() -> None:
    print_section("System Information")
    print(f"  OS: {platform.system()} {platform.release()}")
    print(f"  Python: {platform.python_version()}")
    print(f"  Architecture: {platform.machine()}")
    print(f"  Processor: {platform.processor()}")


def main():
    parser = argparse.ArgumentParser(description="Test PyTorch GPU detection for AMD ROCm")
    parser.add_argument("--verbose", "-v", action="store_true", help="Enable verbose output")
    args = parser.parse_args()
    
    verbose = args.verbose
    
    print_header("RCOM GPU Detection Test")
    
    print_system_info()
    
    print_section("Environment Variables")
    env_vars = check_environment_variables(verbose)
    
    hsa_override = env_vars.get("HSA_OVERRIDE_GFX_VERSION")
    if hsa_override:
        print(f"  [INFO] HSA_OVERRIDE_GFX_VERSION is set to: {hsa_override}")
        print("         This may override GPU architecture detection.")
    else:
        print("  [INFO] HSA_OVERRIDE_GFX_VERSION is not set.")
        print("         If GPU detection fails, try setting it for your GPU:")
        print("         - RX 6800/6900: set HSA_OVERRIDE_GFX_VERSION=10.3.0")
        print("         - RX 7900: set HSA_OVERRIDE_GFX_VERSION=11.0.0")
        print("         - RX 7800/7700: set HSA_OVERRIDE_GFX_VERSION=11.0.1")
    
    print_section("PyTorch Import Test")
    success, version_or_error = test_import_torch()
    
    if success:
        print(f"  [OK] PyTorch imported successfully")
        print(f"       Version: {version_or_error}")
    else:
        print(f"  [FAIL] Failed to import PyTorch")
        print(f"         Error: {version_or_error}")
        return 1
    
    import torch
    
    print_section("GPU Detection")
    info = get_torch_info(torch)
    
    print(f"  CUDA Available: {info['cuda_available']}")
    
    if info.get("rocm_version"):
        print(f"  ROCm/HIP Version: {info['rocm_version']}")
    
    if info["cuda_available"]:
        print(f"  Device Count: {info['device_count']}")
        
        if info["device_name"]:
            print(f"  Device Name: {info['device_name']}")
        
        if info["device_capability"]:
            print(f"  Compute Capability: {info['device_capability']}")
        
        if info["gpu_arch"]:
            print(f"  GPU Architecture: {info['gpu_arch']}")
        
        print("\n  [SUCCESS] GPU detected!")
        
    else:
        print("\n  [FAIL] GPU NOT detected!")
        print("\n  Possible solutions:")
        print("  1. Set HSA_OVERRIDE_GFX_VERSION environment variable")
        print("     CMD: set HSA_OVERRIDE_GFX_VERSION=10.3.0")
        print("     PowerShell: $env:HSA_OVERRIDE_GFX_VERSION = '10.3.0'")
        print("  2. Ensure AMD HIP SDK is installed")
        print("  3. Update AMD graphics driver to latest version")
        print("  4. Try the nightly gfx103x wheels instead of official")
        return 1
    
    print_section("Tensor Operations Test")
    success, message = run_tensor_test(torch, verbose)
    
    if success:
        print(f"  [OK] {message}")
    else:
        print(f"  [FAIL] {message}")
        return 1
    
    print_section("Memory Test")
    success, message = run_memory_test(torch, verbose)
    
    if success:
        print(f"  [OK] {message}")
    else:
        print(f"  [FAIL] {message}")
        return 1
    
    print_header("All Tests Passed!")
    print(f"\n  PyTorch is working correctly with your AMD GPU.")
    print(f"  Device: {info['device_name']}")
    print()
    
    return 0


if __name__ == "__main__":
    sys.exit(main())
