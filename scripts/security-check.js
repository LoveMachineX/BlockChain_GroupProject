// scripts/security-check.js
const { ethers } = require("hardhat");

class SecurityAuditor {
  static async checkCommonVulnerabilities(contract) {
    const checks = [];
    
    // 检查重入保护
    const hasReentrancyGuard = await this.checkReentrancyGuard(contract);
    checks.push({ check: 'Reentrancy Guard', status: hasReentrancyGuard });
    
    // 检查权限控制
    const hasProperAccessControl = await this.checkAccessControl(contract);
    checks.push({ check: 'Access Control', status: hasProperAccessControl });
    
    // 检查整数溢出
    const hasOverflowProtection = await this.checkOverflowProtection(contract);
    checks.push({ check: 'Overflow Protection', status: hasOverflowProtection });
    
    return checks;
  }
  
  static async checkReentrancyGuard(contract) {
    try {
      const bytecode = await ethers.provider.getCode(contract.address);
      return bytecode.includes('ReentrancyGuard');
    } catch (error) {
      return false;
    }
  }
  
  static async generateSecurityReport(contracts) {
    console.log("=== Security Audit Report ===");
    
    for (const [name, contract] of Object.entries(contracts)) {
      console.log(`\nAuditing ${name}...`);
      const results = await this.checkCommonVulnerabilities(contract);
      
      results.forEach(result => {
        console.log(`  ${result.check}: ${result.status ? '✅ PASS' : '❌ FAIL'}`);
      });
    }
  }
}